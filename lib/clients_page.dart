
import 'package:flutter/material.dart';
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

  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    loadClients();
  }

  // =========================
  // تحميل الزبائن
  // =========================

  Future<void> loadClients() async {
    if (mounted) {
      setState(() => isLoading = true);
    }

    try {
      final data = await DatabaseHelper.instance.getClients();

      if (!mounted) return;

      setState(() {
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

  // =========================
  // الرسائل
  // =========================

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

  // =========================
  // إضافة زبون
  // =========================

  void showAddClient() {
    showClientForm();
  }

  // =========================
  // تعديل زبون
  // =========================

  void showEditClient(Map<String, dynamic> client) {
    showClientForm(client: client);
  }

  // =========================
  // نموذج الإضافة والتعديل
  // =========================

  void showClientForm({
    Map<String, dynamic>? client,
  }) {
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
                              'حدث خطأ أثناء حفظ بيانات الزبون: $e',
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
                      : Text(
                          isEditing ? 'تحديث' : 'حفظ',
                        ),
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

  // =========================
  // حذف زبون
  // =========================

  Future<void> confirmDeleteClient(
    Map<String, dynamic> client,
  ) async {
    if (isDeleting) return;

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
      final result =
          await DatabaseHelper.instance.deleteClient(id);

      if (!mounted) return;

      await loadClients();

      if (!mounted) return;

      if (result > 0) {
        showMessage('تم حذف الزبون بنجاح');
      } else {
        showMessage(
          'الزبون غير موجود',
          isError: true,
        );
      }
    } on StateError {
      showMessage(
        'لا يمكن حذف هذا الزبون لأنه مرتبط بعمليات جمع أو نقاط زيارة مسجلة.',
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

  // =========================
  // البحث
  // =========================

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

  // =========================
  // تحرير الموارد
  // =========================

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // =========================
  // واجهة الصفحة
  // =========================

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

        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: ecoGreen,
          foregroundColor: Colors.white,
          onPressed: showAddClient,
          icon: const Icon(Icons.add),
          label: const Text('إضافة زبون'),
        ),

        body: Column(
          children: [
            // البحث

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

            // عدد الزبائن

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

            // القائمة

            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: ecoGreen,
                      ),
                    )

                  : displayedClients.isEmpty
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
                                    padding: const EdgeInsets.only(
                                      top: 8,
                                    ),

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

                                  trailing: Wrap(
                                    spacing: 0,

                                    children: [
                                      IconButton(
                                        tooltip: 'تعديل',

                                        onPressed: isDeleting
                                            ? null
                                            : () {
                                                showEditClient(client);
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
                                  ),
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
