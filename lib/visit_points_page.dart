
import 'package:flutter/material.dart';
import 'database/database_helper.dart';

const Color ecoGreen = Color(0xFF16733B);
const Color ecoYellow = Color(0xFFF2C230);
const Color ecoBackground = Color(0xFFF4F7F4);

class VisitPointsPage extends StatefulWidget {
  const VisitPointsPage({super.key});

  @override
  State<VisitPointsPage> createState() => _VisitPointsPageState();
}

class _VisitPointsPageState extends State<VisitPointsPage> {
  List<Map<String, dynamic>> points = [];
  List<Map<String, dynamic>> clients = [];

  final searchController = TextEditingController();

  bool isLoading = true;
  String? loadError;
  String searchQuery = '';

  List<Map<String, dynamic>> get filteredPoints {
    final query = searchQuery.trim().toLowerCase();

    if (query.isEmpty) return points;

    return points.where((point) {
      final name =
          (point['client_name'] ?? '').toString().toLowerCase();
      final city = (point['city'] ?? '').toString().toLowerCase();
      final address =
          (point['address'] ?? '').toString().toLowerCase();
      final phone =
          (point['client_phone'] ?? '').toString().toLowerCase();

      return name.contains(query) ||
          city.contains(query) ||
          address.contains(query) ||
          phone.contains(query);
    }).toList();
  }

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

      final loadedPoints =
          List<Map<String, dynamic>>.from(results[0]);

      loadedPoints.sort((a, b) {
        final orderA = (a['sort_order'] as num?)?.toInt() ?? 0;
        final orderB = (b['sort_order'] as num?)?.toInt() ?? 0;

        final comparison = orderA.compareTo(orderB);

        if (comparison != 0) return comparison;

        final idA = (a['id'] as num?)?.toInt() ?? 0;
        final idB = (b['id'] as num?)?.toInt() ?? 0;

        return idA.compareTo(idB);
      });

      if (!mounted) return;

      setState(() {
        points = loadedPoints;
        clients = List<Map<String, dynamic>>.from(results[1]);
        isLoading = false;
        loadError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        loadError = 'تعذر تحميل نقاط الزيارة. حاول مرة أخرى.';
      });
    }
  }

  // التحقق من عدم تكرار الزبون في التوزيع

  bool isClientAlreadyAssigned(
    int clientId, {
    int? editingPointId,
  }) {
    return points.any((point) {
      final existingClientId =
          (point['client_id'] as num?)?.toInt();

      final existingPointId =
          (point['id'] as num?)?.toInt();

      return existingClientId == clientId &&
          existingPointId != editingPointId;
    });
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

    final oldClientId =
        (point?['client_id'] as num?)?.toInt();

    // التأكد من أن الزبون المحدد موجود فعلاً في القائمة.
    int? selectedClient = clients.any(
      (client) => (client['id'] as num?)?.toInt() == oldClientId,
    )
        ? oldClientId
        : null;

    final cityController = TextEditingController(
      text: point?['city']?.toString() ?? '',
    );

    final addressController = TextEditingController(
      text: point?['address']?.toString() ?? '',
    );

    final orderController = TextEditingController(
      text: (point?['sort_order'] ?? points.length + 1).toString(),
    );

    bool isSaving = false;

    try {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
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
                          border: OutlineInputBorder(),
                        ),
                        items: clients.map((client) {
                          final id =
                              (client['id'] as num).toInt();

                          final name =
                              client['name']?.toString() ?? '';

                          return DropdownMenuItem<int>(
                            value: id,
                            child: Text(
                              name,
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
                          if (value == null) {
                            return 'اختر الزبون';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 14),

                      TextFormField(
                        controller: cityController,
                        enabled: !isSaving,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'المدينة',
                          prefixIcon: Icon(Icons.location_city),
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 14),

                      TextFormField(
                        controller: addressController,
                        enabled: !isSaving,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'العنوان',
                          prefixIcon: Icon(Icons.location_on),
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 14),

                      TextFormField(
                        controller: orderController,
                        enabled: !isSaving,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'ترتيب الزيارة',
                          helperText: 'مثلاً: 1، 2، 3...',
                          prefixIcon: Icon(Icons.sort),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          final order = int.tryParse(
                            (value ?? '').trim(),
                          );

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
                          if (!formKey.currentState!.validate()) {
                            return;
                          }

                          final clientId = selectedClient!;

                          if (isClientAlreadyAssigned(
                            clientId,
                            editingPointId:
                                (point?['id'] as num?)?.toInt(),
                          )) {
                            ScaffoldMessenger.of(dialogContext)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'هذا الزبون موجود بالفعل في نقاط التوزيع',
                                ),
                              ),
                            );
                            return;
                          }

                          setDialogState(() {
                            isSaving = true;
                          });

                          final data = <String, dynamic>{
                            'client_id': clientId,
                            'city': cityController.text.trim(),
                            'address': addressController.text.trim(),
                            'sort_order': int.parse(
                              orderController.text.trim(),
                            ),
                          };

                          try {
                            if (point == null) {
                              await DatabaseHelper.instance
                                  .addVisitPoint(data);
                            } else {
                              await DatabaseHelper.instance
                                  .updateVisitPoint(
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
                                backgroundColor: ecoGreen,
                                content: Text(
                                  point == null
                                      ? 'تمت إضافة نقطة الزيارة بنجاح'
                                      : 'تم تعديل نقطة الزيارة بنجاح',
                                ),
                              ),
                            );
                          } catch (e) {
                            if (!dialogContext.mounted) return;

                            setDialogState(() {
                              isSaving = false;
                            });

                            ScaffoldMessenger.of(dialogContext)
                                .showSnackBar(
                              SnackBar(
                                content: Text('تعذر الحفظ: $e'),
                              ),
                            );
                          }
                        },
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
        ),
      );
    } finally {
      cityController.dispose();
      addressController.dispose();
      orderController.dispose();
    }
  }

  // حذف نقطة الزيارة

  Future<void> deletePoint(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف نقطة الزيارة'),
        content: const Text(
          'هل أنت متأكد من حذف هذه النقطة من التوزيع؟',
        ),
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
        const SnackBar(
          content: Text('تم حذف نقطة الزيارة'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تعذر حذف النقطة: $e'),
        ),
      );
    }
  }

  // بطاقة نقطة الزيارة

  Widget buildPointCard(Map<String, dynamic> point) {
    final sortOrder =
        (point['sort_order'] as num?)?.toInt() ?? 0;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),

        leading: CircleAvatar(
          radius: 23,
          backgroundColor: ecoGreen,
          child: Text(
            sortOrder > 0 ? '$sortOrder' : '-',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        title: Text(
          point['client_name']?.toString() ?? 'زبون غير معروف',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: ecoGreen,
          ),
        ),

        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if ((point['city'] ?? '').toString().isNotEmpty)
                Text('المدينة: ${point['city']}'),

              if ((point['address'] ?? '').toString().isNotEmpty)
                Text('العنوان: ${point['address']}'),

              if ((point['client_phone'] ?? '').toString().isNotEmpty)
                Text('الهاتف: ${point['client_phone']}'),

              const SizedBox(height: 5),

              Row(
                children: [
                  const Icon(
                    Icons.format_list_numbered,
                    size: 17,
                    color: ecoGreen,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'ترتيب الزيارة: $sortOrder',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              showPointDialog(point: point);
            } else if (value == 'delete') {
              final id = (point['id'] as num).toInt();
              deletePoint(id);
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, color: ecoGreen),
                  SizedBox(width: 8),
                  Text('تعديل'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete_outline, color: Colors.red),
                  SizedBox(width: 8),
                  Text('حذف'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayedPoints = filteredPoints;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ecoBackground,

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
              onPressed: isLoading ? null : () => loadData(),
              icon: const Icon(Icons.refresh),
              tooltip: 'تحديث',
            ),
          ],
        ),

        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: ecoGreen,
          foregroundColor: Colors.white,
          onPressed: isLoading ? null : () => showPointDialog(),
          icon: const Icon(Icons.add_location_alt),
          label: const Text('إضافة نقطة'),
        ),

        body: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: ecoGreen,
                ),
              )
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
                : Column(
                    children: [
                      // إحصائيات نقاط التوزيع

                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              color: ecoGreen,
                              size: 30,
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'إجمالي نقاط الزيارة',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            Text(
                              '${points.length}',
                              style: const TextStyle(
                                color: ecoGreen,
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // البحث

                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        child: TextField(
                          controller: searchController,
                          onChanged: (value) {
                            setState(() {
                              searchQuery = value;
                            });
                          },
                          decoration: InputDecoration(
                            hintText: 'ابحث عن زبون أو مدينة أو هاتف...',
                            prefixIcon: const Icon(
                              Icons.search,
                              color: ecoGreen,
                            ),
                            suffixIcon: searchQuery.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      searchController.clear();
                                      setState(() {
                                        searchQuery = '';
                                      });
                                    },
                                    icon: const Icon(Icons.clear),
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

                      // القائمة

                      Expanded(
                        child: displayedPoints.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      searchQuery.isNotEmpty
                                          ? Icons.search_off
                                          : Icons.location_off,
                                      size: 60,
                                      color: Colors.grey.shade400,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      searchQuery.isNotEmpty
                                          ? 'لا توجد نتائج مطابقة'
                                          : 'لا توجد نقاط زيارة بعد',
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      searchQuery.isNotEmpty
                                          ? 'جرّب البحث باسم آخر'
                                          : 'اضغط على إضافة نقطة للبدء',
                                    ),
                                  ],
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: () =>
                                    loadData(showLoading: false),
                                child: ListView.builder(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(
                                    14, 8, 14, 90,
                                  ),
                                  itemCount: displayedPoints.length,
                                  itemBuilder: (context, index) {
                                    return buildPointCard(
                                      displayedPoints[index],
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
