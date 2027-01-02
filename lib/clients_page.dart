
import 'package:flutter/material.dart';

import 'auth_service.dart';
import 'database/database_helper.dart';

const Color ecoGreen = Color(0xFF16733B);
const Color ecoYellow = Color(0xFFF2C230);
const Color ecoBackground = Color(0xFFF4F7F4);

class ClientsPage extends StatefulWidget {
  const ClientsPage({super.key});

  @override
  State<ClientsPage> createState() => _ClientsPageState();
}

class _ClientsPageState extends State<ClientsPage> {
  List<Map<String, dynamic>> clients = [];

  final searchController = TextEditingController();

  bool isLoading = true;
  bool isDeleting = false;
  bool hasAccess = false;

  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    initializePage();
  }

  // التحقق من صلاحية الزبائن
  Future<bool> checkPermission() async {
    return AuthService.instance.hasPermission('clients');
  }

  Future<void> initializePage() async {
    try {
      final allowed = await checkPermission();

      if (!mounted) return;

      setState(() {
        hasAccess = allowed;
      });

      if (allowed) {
        await loadClients();
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      showMessage('تعذر التحقق من الصلاحيات: $e', isError: true);
    }
  }

  // تحميل الزبائن
  Future<void> loadClients() async {
    if (!mounted) return;

    setState(() => isLoading = true);

    try {
      final allowed = await checkPermission();

      if (!mounted) return;

      if (!allowed) {
        setState(() {
          hasAccess = false;
          clients = [];
          isLoading = false;
        });
        return;
      }

      final data = await DatabaseHelper.instance.getClients();

      if (!mounted) return;

      setState(() {
        hasAccess = true;
        clients = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      showMessage(
        'تعذر تحميل قائمة الزبائن: $e',
        isError: true,
      );
    }
  }

  // الرسائل
  void showMessage(
    String message, {
    bool isError = false,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : ecoGreen,
      ),
    );
  }

  // إضافة زبون
  void showAddClient() {
    if (!hasAccess) return;
    showClientForm();
  }

  // تعديل زبون
  void showEditClient(Map<String, dynamic> client) {
    if (!hasAccess) return;
    showClientForm(client: client);
  }

  // نموذج الإضافة والتعديل
  void showClientForm({
    Map<String, dynamic>? client,
  }) {
    if (!hasAccess) return;

    final bool isEditing = client != null;

    final int? clientId = isEditing
        ? client['id'] as int
        : null;

    final nameController = TextEditingController(
      text: (client?['name'] ?? '').toString(),
    );

    final addressController = TextEditingController(
      text: (client?['address'] ?? '').toString(),
    );

    final phoneController = TextEditingController(
      text: (client?['phone'] ?? '').toString(),
    );

    final formKey = GlobalKey<FormState>();

    bool dialogSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: Text(
                isEditing
                    ? 'تعديل بيانات الزبون'
                    : 'إضافة زبون جديد',
                style: const TextStyle(
                  color: ecoGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'اسم المحل أو الزبون',
                          prefixIcon: Icon(Icons.store),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'يرجى إدخال اسم الزبون';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: addressController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'العنوان',
                          prefixIcon: Icon(Icons.location_on),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'رقم الهاتف',
                          prefixIcon: Icon(Icons.phone),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: dialogSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  onPressed: dialogSaving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) {
                            return;
                          }

                          setDialogState(() {
                            dialogSaving = true;
                          });

                          try {
                            // إعادة التحقق قبل الحفظ
                            final allowed = await checkPermission();

                            if (!allowed) {
                              throw StateError(
                                'ليست لديك صلاحية إدارة الزبائن',
                              );
                            }

                            final data = {
                              'name': nameController.text.trim(),
                              'address': addressController.text.trim(),
                              'phone': phoneController.text.trim(),
                            };

                            if (isEditing) {
                              await DatabaseHelper.instance
                                  .updateClient(clientId!, data);
                            } else {
                              await DatabaseHelper.instance
                                  .addClient(data);
                            }

                            if (!mounted) return;

                            Navigator.pop(dialogContext);

                            await loadClients();

                            showMessage(
                              isEditing
                                  ? 'تم تعديل بيانات الزبون بنجاح'
                                  : 'تمت إضافة الزبون بنجاح',
                            );
                          } catch (e) {
                            setDialogState(() {
                              dialogSaving = false;
                            });

                            if (!mounted) return;

                            showMessage(
                              'تعذر حفظ بيانات الزبون: $e',
                              isError: true,
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ecoGreen,
                    foregroundColor: Colors.white,
                  ),
                  child: dialogSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(isEditing ? 'تحديث' : 'حفظ'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      nameController.dispose();
      addressController.dispose();
      phoneController.dispose();
    });
  }

  // حذف زبون
  Future<void> confirmDeleteClient(
    Map<String, dynamic> client,
  ) async {
    if (isDeleting || !hasAccess) return;

    final int id = client['id'] as int;
    final String name = (client['name'] ?? '').toString();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: Text(
            'هل تريد حقاً حذف الزبون "$name"؟\n\n'
            'لا يمكن التراجع عن هذه العملية.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => isDeleting = true);

    try {
      // إعادة التحقق قبل الحذف
      final allowed = await checkPermission();

      if (!allowed) {
        throw StateError('ليست لديك صلاحية حذف الزبائن');
      }

      final result =
          await DatabaseHelper.instance.deleteClient(id);

      if (!mounted) return;

      await loadClients();

      if (!mounted) return;

      if (result > 0) {
        showMessage('تم حذف الزبون بنجاح');
      } else {
        showMessage('الزبون غير موجود', isError: true);
      }
    } on StateError {
      showMessage(
        'لا يمكن حذف الزبون: قد يكون مرتبطاً بعمليات جمع أو نقاط زيارة، أو لا تملك صلاحية الحذف.',
        isError: true,
      );
    } catch (e) {
      showMessage(
        'حدث خطأ أثناء حذف الزبون: $e',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => isDeleting = false);
      }
    }
  }

  // البحث
  List<Map<String, dynamic>> get filteredClients {
    final query = searchQuery.trim().toLowerCase();

    if (query.isEmpty) return clients;

    return clients.where((client) {
      final name =
          (client['name'] ?? '').toString().toLowerCase();

      final address =
          (client['address'] ?? '').toString().toLowerCase();

      final phone =
          (client['phone'] ?? '').toString().toLowerCase();

      return name.contains(query) ||
          address.contains(query) ||
          phone.contains(query);
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // واجهة الصفحة
  @override
  Widget build(BuildContext context) {
    final displayedClients = filteredClients;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ecoBackground,
        appBar: AppBar(
          title: const Text(
            'الزبائن والمحلات',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: ecoGreen,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),

        // لا يظهر زر الإضافة إلا عند امتلاك الصلاحية
        floatingActionButton: hasAccess
            ? FloatingActionButton.extended(
                backgroundColor: ecoGreen,
                foregroundColor: Colors.white,
                onPressed: showAddClient,
                icon: const Icon(Icons.add),
                label: const Text('إضافة زبون'),
              )
            : null,

        body: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: ecoGreen,
                ),
              )
            : !hasAccess
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.lock_outline,
                            size: 65,
                            color: Colors.redAccent,
                          ),
                          SizedBox(height: 15),
                          Text(
                            'ليس لديك إذن للوصول إلى قسم الزبائن.\nيرجى التواصل مع المدير.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: TextField(
                          controller: searchController,
                          onChanged: (value) {
                            setState(() {
                              searchQuery = value;
                            });
                          },
                          decoration: InputDecoration(
                            hintText: 'البحث عن زبون أو محل...',
                            prefixIcon: const Icon(
                              Icons.search,
                              color: ecoGreen,
                            ),
                            suffixIcon: searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      searchController.clear();
                                      setState(() {
                                        searchQuery = '';
                                      });
                                    },
                                  )
                                : null,
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.store,
                              color: ecoGreen,
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'عدد الزبائن المسجلين:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${clients.length}',
                              style: const TextStyle(
                                color: ecoGreen,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: displayedClients.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.store_outlined,
                                      size: 65,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      clients.isEmpty
                                          ? 'لا توجد محلات مسجلة حالياً'
                                          : 'لا توجد نتائج مطابقة للبحث',
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : RefreshIndicator(
                                color: ecoGreen,
                                onRefresh: loadClients,
                                child: ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(
                                    12,
                                    8,
                                    12,
                                    90,
                                  ),
                                  itemCount: displayedClients.length,
                                  itemBuilder: (context, index) {
                                    final client =
                                        displayedClients[index];

                                    final name =
                                        (client['name'] ?? '').toString();

                                    final address =
                                        (client['address'] ?? '').toString();

                                    final phone =
                                        (client['phone'] ?? '').toString();

                                    return Card(
                                      elevation: 2,
                                      color: Colors.white,
                                      margin: const EdgeInsets.only(
                                        bottom: 10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14),
                                      ),
                                      child: ListTile(
                                        contentPadding:
                                            const EdgeInsets.all(12),
                                        leading: const CircleAvatar(
                                          backgroundColor: ecoYellow,
                                          child: Icon(
                                            Icons.store,
                                            color: ecoGreen,
                                          ),
                                        ),
                                        title: Text(
                                          name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        subtitle: Padding(
                                          padding:
                                              const EdgeInsets.only(top: 8),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              if (address.isNotEmpty)
                                                Text('العنوان: $address'),
                                              if (phone.isNotEmpty)
                                                Text('الهاتف: $phone'),
                                            ],
                                          ),
                                        ),

                                        // أزرار التعديل والحذف
                                        // لا تظهر دون صلاحية
                                        trailing: hasAccess
                                            ? Wrap(
                                                spacing: 0,
                                                children: [
                                                  IconButton(
                                                    tooltip: 'تعديل',
                                                    onPressed: isDeleting
                                                        ? null
                                                        : () {
                                                            showEditClient(
                                                              client,
                                                            );
                                                          },
                                                    icon: const Icon(
                                                      Icons.edit,
                                                      color: ecoGreen,
                                                    ),
                                                  ),
                                                  IconButton(
                                                    tooltip: 'حذف',
                                                    onPressed: isDeleting
                                                        ? null
                                                        : () {
                                                            confirmDeleteClient(
                                                              client,
                                                            );
                                                          },
                                                    icon: const Icon(
                                                      Icons.delete_outline,
                                                      color: Colors.red,
                                                    ),
                                                  ),
                                                ],
                                              )
                                            : null,
                                      ),
                                    );
                                  },
                                ),
                              ),
                      ),
                    ],
                  ),
      ),
    );
  }
}
