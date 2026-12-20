
import 'package:flutter/material.dart';
import 'database/database_helper.dart';

const Color ecoGreen = Color(0xFF16733B);
const Color ecoYellow = Color(0xFFF2C230);

class ClientsPage extends StatefulWidget {
  const ClientsPage({super.key});

  @override
  State<ClientsPage> createState() => _ClientsPageState();
}

class _ClientsPageState extends State<ClientsPage> {
  List<Map<String, dynamic>> clients = [];

  final nameController = TextEditingController();
  final addressController = TextEditingController();
  final phoneController = TextEditingController();

  final searchController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  bool isLoading = true;
  bool isSaving = false;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    loadClients();
  }

  Future<void> loadClients() async {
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

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر تحميل قائمة الزبائن'),
        ),
      );
    }
  }

  Future<void> addClient(BuildContext dialogContext) async {
    if (isSaving) return;

    if (!formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    try {
      await DatabaseHelper.instance.addClient({
        'name': nameController.text.trim(),
        'address': addressController.text.trim(),
        'phone': phoneController.text.trim(),
      });

      if (!mounted) return;

      nameController.clear();
      addressController.clear();
      phoneController.clear();

      Navigator.pop(dialogContext);

      await loadClients();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تمت إضافة الزبون بنجاح'),
          backgroundColor: ecoGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('حدث خطأ أثناء حفظ بيانات الزبون'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  void showAddClient() {
    nameController.clear();
    addressController.clear();
    phoneController.clear();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('إضافة زبون جديد'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'اسم المحل أو الزبون',
                      prefixIcon: Icon(Icons.store),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'يرجى إدخال اسم الزبون';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: addressController,
                    decoration: const InputDecoration(
                      labelText: 'العنوان',
                      prefixIcon: Icon(Icons.location_on),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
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
              onPressed: isSaving
                  ? null
                  : () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () => addClient(dialogContext),
              style: ElevatedButton.styleFrom(
                backgroundColor: ecoGreen,
                foregroundColor: Colors.white,
              ),
              child: isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('حفظ'),
            ),
          ],
        );
      },
    );
  }

  List<Map<String, dynamic>> get filteredClients {
    if (searchQuery.trim().isEmpty) return clients;

    return clients.where((client) {
      final name = (client['name'] ?? '').toString();
      final address = (client['address'] ?? '').toString();
      final phone = (client['phone'] ?? '').toString();

      final query = searchQuery.toLowerCase();

      return name.toLowerCase().contains(query) ||
          address.toLowerCase().contains(query) ||
          phone.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void dispose() {
    nameController.dispose();
    addressController.dispose();
    phoneController.dispose();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayedClients = filteredClients;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'الزبائن والمحلات',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: ecoGreen,
          foregroundColor: Colors.white,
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
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() => searchQuery = value);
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
                            setState(() => searchQuery = '');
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
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(Icons.store, color: ecoGreen),
                  const SizedBox(width: 8),
                  const Text(
                    'عدد الزبائن المسجلين:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Text(
                    '${clients.length}',
                    style: const TextStyle(
                      color: ecoGreen,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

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
                            mainAxisAlignment: MainAxisAlignment.center,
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
                              12, 8, 12, 90,
                            ),
                            itemCount: displayedClients.length,
                            itemBuilder: (context, index) {
                              final client = displayedClients[index];

                              final name =
                                  (client['name'] ?? '').toString();
                              final address =
                                  (client['address'] ?? '').toString();
                              final phone =
                                  (client['phone'] ?? '').toString();

                              return Card(
                                elevation: 2,
                                color: Colors.white,
                                margin: const EdgeInsets.only(bottom: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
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
                                    padding: const EdgeInsets.only(top: 8),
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
