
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

  @override
  void initState() {
    super.initState();
    loadClients();
  }

  Future<void> loadClients() async {
    final data = await DatabaseHelper.instance.getClients();
    if (!mounted) return;
    setState(() => clients = data);
  }

  Future<void> addClient() async {
    if (nameController.text.trim().isEmpty) return;

    await DatabaseHelper.instance.addClient({
      'name': nameController.text.trim(),
      'address': addressController.text.trim(),
      'phone': phoneController.text.trim(),
    });

    nameController.clear();
    addressController.clear();
    phoneController.clear();

    if (!mounted) return;
    Navigator.pop(context);
    await loadClients();
  }

  void showAddClient() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إضافة زبون جديد'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'اسم المحل أو الزبون',
                  prefixIcon: Icon(Icons.store),
                ),
              ),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: 'العنوان',
                  prefixIcon: Icon(Icons.location_on),
                ),
              ),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'رقم الهاتف',
                  prefixIcon: Icon(Icons.phone),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: addClient,
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    addressController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الزبائن والمحلات'),
          backgroundColor: ecoGreen,
          foregroundColor: Colors.white,
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: ecoGreen,
          foregroundColor: Colors.white,
          onPressed: showAddClient,
          child: const Icon(Icons.add),
        ),
        body: clients.isEmpty
            ? const Center(
                child: Text('لا توجد محلات مسجلة حالياً'),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: clients.length,
                itemBuilder: (context, index) {
                  final client = clients[index];

                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: ecoYellow,
                        child: Icon(Icons.store, color: ecoGreen),
                      ),
                      title: Text(client['name'] ?? ''),
                      subtitle: Text(
                        '${client['address'] ?? ''}\n'
                        '${client['phone'] ?? ''}',
                      ),
                      isThreeLine: true,
                    ),
                  );
                },
              ),
      ),
    );
  }
}

