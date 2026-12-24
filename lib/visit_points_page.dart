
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
  String? loadError;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData({bool showLoading = true}) async {
    if (showLoading && mounted) {
      setState(() {
        isLoading = true;
        loadError = null;
      });
    }

    try {
      final results = await Future.wait([
        DatabaseHelper.instance.getVisitPoints(),
        DatabaseHelper.instance.getClients(),
      ]);

      final loadedPoints = List<Map<String, dynamic>>.from(results[0]);

      loadedPoints.sort((a, b) {
        final orderA = (a['sort_order'] as num?)?.toInt() ?? 0;
        final orderB = (b['sort_order'] as num?)?.toInt() ?? 0;
        return orderA.compareTo(orderB);
      });

      if (!mounted) return;

      setState(() {
        points = loadedPoints;
        clients = results[1];
        isLoading = false;
        loadError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        loadError = 'تعذر تحميل نقاط الزيارة';
      });
    }
  }

  Future<void> showPointDialog({
    Map<String, dynamic>? point,
  }) async {
    if (clients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('أضف زبوناً أولاً قبل إضافة نقطة زيارة'),
        ),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();

    int? selectedClient =
        (point?['client_id'] as num?)?.toInt();

    final cityController =
        TextEditingController(text: point?['city']?.toString() ?? '');

    final addressController =
        TextEditingController(text: point?['address']?.toString() ?? '');

    final orderController = TextEditingController(
      text: (point?['sort_order'] ?? points.length + 1).toString(),
    );

    bool isSaving = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(
            point == null
                ? 'إضافة نقطة زيارة'
                : 'تعديل نقطة الزيارة',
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
                        value: (client['id'] as num).toInt(),
                        child: Text(
                          client['name']?.toString() ?? '',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: isSaving
                        ? null
                        : (value) {
                            setDialogState(() {
                              selectedClient = value;
                            });
                          },
                    validator: (value) {
                      if (value == null) return 'اختر الزبون';
                      return null;
                    },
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
                      final order = int.tryParse(value ?? '');

                      if (order == null || order <= 0) {
                        return 'أدخل رقماً صحيحاً أكبر من صفر';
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
              onPressed: isSaving
                  ? null
                  : () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ecoGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: isSaving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;

                      setDialogState(() {
                        isSaving = true;
                      });

                      final data = {
                        'client_id': selectedClient,
                        'city': cityController.text.trim(),
                        'address': addressController.text.trim(),
                        'sort_order':
                            int.parse(orderController.text.trim()),
                      };

                      try {
                        if (point == null) {
                          await DatabaseHelper.instance
                              .addVisitPoint(data);
                        } else {
                          await DatabaseHelper.instance.updateVisitPoint(
                            (point['id'] as num).toInt(),
                            data,
                          );
                        }

                        if (!dialogContext.mounted) return;

                        Navigator.pop(dialogContext);

                        await loadData(showLoading: false);

                        if (!mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              point == null
                                  ? 'تمت إضافة نقطة الزيارة'
                                  : 'تم تعديل نقطة الزيارة',
                            ),
                          ),
                        );
                      } catch (e) {
                        if (!dialogContext.mounted) return;

                        setDialogState(() {
                          isSaving = false;
                        });

                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          SnackBar(
                            content: Text('تعذر الحفظ: $e'),
                          ),
                        );
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('حفظ'),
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
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف نقطة الزيارة'),
        content: const Text('هل تريد حذف هذه النقطة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'حذف',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await DatabaseHelper.instance.deleteVisitPoint(id);
      await loadData(showLoading: false);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حذف نقطة الزيارة')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر حذف النقطة: $e')),
      );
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
        actions: [
          IconButton(
            onPressed: () => loadData(),
            icon: const Icon(Icons.refresh),
            tooltip: 'تحديث',
          ),
        ],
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
          : loadError != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 55,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 12),
                      Text(loadError!),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => loadData(),
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                )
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
                      onRefresh: () => loadData(showLoading: false),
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
                                point['client_name']?.toString() ??
                                    'زبون غير معروف',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: ecoGreen,
                                ),
                              ),

                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 7),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    if ((point['city'] ?? '')
                                        .toString()
                                        .isNotEmpty)
                                      Text('المدينة: ${point['city']}'),

                                    if ((point['address'] ?? '')
                                        .toString()
                                        .isNotEmpty)
                                      Text('العنوان: ${point['address']}'),

                                    Text(
                                      'الترتيب: ${point['sort_order']}',
                                    ),

                                    if ((point['client_phone'] ?? '')
                                        .toString()
                                        .isNotEmpty)
                                      Text(
                                        'الهاتف: ${point['client_phone']}',
                                      ),
                                  ],
                                ),
                              ),

                              trailing: PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    showPointDialog(point: point);
                                  } else if (value == 'delete') {
                                    final id =
                                        (point['id'] as num).toInt();
                                    deletePoint(id);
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
