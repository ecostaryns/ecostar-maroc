
import 'package:flutter/material.dart';
import 'database/database_helper.dart';

const Color ecoGreen = Color(0xFF16733B);
const Color ecoYellow = Color(0xFFF2C230);

class VisitPointsPage extends StatefulWidget {
  const VisitPointsPage({super.key});

  @override
  State<VisitPointsPage> createState() => _VisitPointsPageState();
}

class _VisitPointsPageState extends State<VisitPointsPage> {
  List<Map<String, dynamic>> points = [];
  List<Map<String, dynamic>> clients = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final results = await Future.wait([
        DatabaseHelper.instance.getVisitPoints(),
        DatabaseHelper.instance.getClients(),
      ]);

      if (!mounted) return;

      setState(() {
        points = results[0];
        clients = results[1];
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  Future<void> showPointDialog({
    Map<String, dynamic>? point,
  }) async {
    if (clients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('أضف زبوناً أولاً'),
        ),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    int? selectedClient = point?['client_id'];
    final cityController =
        TextEditingController(text: point?['city'] ?? '');
    final addressController =
        TextEditingController(text: point?['address'] ?? '');
    final orderController = TextEditingController(
      text: (point?['sort_order'] ?? points.length + 1).toString(),
    );

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            point == null ? 'إضافة نقطة زيارة' : 'تعديل نقطة الزيارة',
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: selectedClient,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'الزبون',
                      prefixIcon: Icon(Icons.person),
                    ),
                    items: clients.map((client) {
                      return DropdownMenuItem<int>(
                        value: client['id'] as int,
                        child: Text(client['name'].toString()),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        selectedClient = value;
                      });
                    },
                    validator: (value) =>
                        value == null ? 'اختر الزبون' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: cityController,
                    decoration: const InputDecoration(
                      labelText: 'المدينة',
                      prefixIcon: Icon(Icons.location_city),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: addressController,
                    decoration: const InputDecoration(
                      labelText: 'العنوان',
                      prefixIcon: Icon(Icons.location_on),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: orderController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'ترتيب الزيارة',
                      prefixIcon: Icon(Icons.sort),
                    ),
                    validator: (value) {
                      if (int.tryParse(value ?? '') == null) {
                        return 'أدخل رقماً صحيحاً';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ecoGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final data = {
                  'client_id': selectedClient,
                  'city': cityController.text.trim(),
                  'address': addressController.text.trim(),
                  'sort_order': int.parse(orderController.text),
                };

                try {
                  if (point == null) {
                    await DatabaseHelper.instance.addVisitPoint(data);
                  } else {
                    await DatabaseHelper.instance.updateVisitPoint(
                      point['id'] as int,
                      data,
                    );
                  }

                  if (!dialogContext.mounted) return;
                  Navigator.pop(dialogContext);
                  await loadData();
                } catch (e) {
                  if (!dialogContext.mounted) return;
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(content: Text('حدث خطأ: $e')),
                  );
                }
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );

    cityController.dispose();
    addressController.dispose();
    orderController.dispose();
  }

  Future<void> deletePoint(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف نقطة الزيارة'),
        content: const Text('هل تريد حذف هذه النقطة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'حذف',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DatabaseHelper.instance.deleteVisitPoint(id);
      await loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F4),
      appBar: AppBar(
        title: const Text(
          'نقاط الزيارة',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: ecoGreen,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: ecoGreen,
        foregroundColor: Colors.white,
        onPressed: () => showPointDialog(),
        icon: const Icon(Icons.add_location_alt),
        label: const Text('إضافة نقطة'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : points.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.location_off,
                        size: 65,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'لا توجد نقاط زيارة بعد',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text('اضغط على إضافة نقطة للبدء'),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadData,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: points.length,
                    itemBuilder: (context, index) {
                      final point = points[index];

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: CircleAvatar(
                            backgroundColor: ecoGreen,
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            point['client_name']?.toString() ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: ecoGreen,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 7),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if ((point['city'] ?? '').toString().isNotEmpty)
                                  Text('المدينة: ${point['city']}'),
                                if ((point['address'] ?? '').toString().isNotEmpty)
                                  Text('العنوان: ${point['address']}'),
                                Text('الترتيب: ${point['sort_order']}'),
                                if ((point['client_phone'] ?? '').toString().isNotEmpty)
                                  Text('الهاتف: ${point['client_phone']}'),
                              ],
                            ),
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                showPointDialog(point: point);
                              } else if (value == 'delete') {
                                deletePoint(point['id'] as int);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('تعديل'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('حذف'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
