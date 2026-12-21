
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
  String searchQuery = '';

  final searchController = TextEditingController();
  final cityController = TextEditingController();
  final addressController = TextEditingController();

  int? selectedClientId;
  int? editingId;
  bool isSaving = false;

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

  List<Map<String, dynamic>> get filteredPoints {
    if (searchQuery.trim().isEmpty) return points;

    return points.where((point) {
      final name = (point['client_name'] ?? '').toString();
      final city = (point['city'] ?? '').toString();
      final address = (point['address'] ?? '').toString();

      final query = searchQuery.toLowerCase();

      return name.toLowerCase().contains(query) ||
          city.toLowerCase().contains(query) ||
          address.toLowerCase().contains(query);
    }).toList();
  }

  void showPointDialog({Map<String, dynamic>? point}) {
    editingId = point?['id'];
    selectedClientId = point?['client_id'];

    cityController.text = (point?['city'] ?? '').toString();
    addressController.text = (point?['address'] ?? '').toString();

    if (clients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إضافة زبون أولاً'),
        ),
      );
      return;
    }

    if (selectedClientId != null &&
        !clients.any((c) => c['id'] == selectedClientId)) {
      selectedClientId = null;
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return AlertDialog(
              title: Text(
                point == null
                    ? 'إضافة نقطة زيارة'
                    : 'تعديل نقطة الزيارة',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      value: selectedClientId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'اختر الزبون',
                        prefixIcon: Icon(Icons.store),
                        border: OutlineInputBorder(),
                      ),
                      items: clients.map((client) {
                        return DropdownMenuItem<int>(
                          value: client['id'] as int,
                          child: Text(
                            client['name'].toString(),
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        dialogSetState(() {
                          selectedClientId = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: cityController,
                      decoration: const InputDecoration(
                        labelText: 'المدينة',
                        prefixIcon: Icon(Icons.location_city),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: addressController,
                      decoration: const InputDecoration(
                        labelText: 'العنوان أو تفاصيل الموقع',
                        prefixIcon: Icon(Icons.location_on),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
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
                      : () async {
                          if (selectedClientId == null) return;

                          dialogSetState(() => isSaving = true);

                          try {
                            final data = {
                              'client_id': selectedClientId,
                              'city': cityController.text.trim(),
                              'address': addressController.text.trim(),
                              'sort_order': point == null
                                  ? points.length + 1
                                  : point['sort_order'],
                            };

                            if (editingId == null) {
                              await DatabaseHelper.instance
                                  .addVisitPoint(data);
                            } else {
                              await DatabaseHelper.instance
                                  .updateVisitPoint(editingId!, data);
                            }

                            if (!mounted) return;

                            Navigator.pop(dialogContext);

                            setState(() => isSaving = false);
                            await loadData();

                            if (!mounted) return;

                            ScaffoldMessenger.of(this.context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text('تم حفظ نقطة الزيارة بنجاح'),
                                backgroundColor: ecoGreen,
                              ),
                            );
                          } catch (e) {
                            dialogSetState(() => isSaving = false);
                            ScaffoldMessenger.of(this.context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text('حدث خطأ أثناء الحفظ'),
                              ),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ecoGreen,
                    foregroundColor: Colors.white,
                  ),
                  child: isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('حفظ'),
                ),
              ],
            );
          },
        );
      },
    );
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
  void dispose() {
    searchController.dispose();
    cityController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayedPoints = filteredPoints;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'نقاط الزيارة',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: ecoGreen,
          foregroundColor: Colors.white,
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => showPointDialog(),
          backgroundColor: ecoGreen,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_location_alt),
          label: const Text('إضافة نقطة'),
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
                  hintText: 'البحث عن محل أو مدينة...',
                  prefixIcon: const Icon(Icons.search, color: ecoGreen),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            searchController.clear();
                            setState(() => searchQuery = '');
                          },
                          icon: const Icon(Icons.clear),
                        )
                      : null,
                  filled: true,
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
                  const Icon(Icons.pin_drop, color: ecoGreen),
                  const SizedBox(width: 8),
                  const Text(
                    'إجمالي نقاط الزيارة:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Text(
                    '${points.length}',
                    style: const TextStyle(
                      color: ecoGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 19,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: ecoGreen),
                    )
                  : displayedPoints.isEmpty
                      ? const Center(
                          child: Text(
                            'لا توجد نقاط زيارة مسجلة',
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: loadData,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(
                              12, 8, 12, 90,
                            ),
                            itemCount: displayedPoints.length,
                            itemBuilder: (context, index) {
                              final point = displayedPoints[index];

                              return Card(
                                elevation: 2,
                                margin: const EdgeInsets.only(bottom: 10),
                                child: ListTile(
                                  leading: const CircleAvatar(
                                    backgroundColor: ecoYellow,
                                    child: Icon(
                                      Icons.location_on,
                                      color: ecoGreen,
                                    ),
                                  ),
                                  title: Text(
                                    point['client_name']?.toString() ?? '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(
                                    [
                                      if ((point['city'] ?? '').toString().isNotEmpty)
                                        point['city'].toString(),
                                      if ((point['address'] ?? '').toString().isNotEmpty)
                                        point['address'].toString(),
                                    ].join(' - '),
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
            ),
          ],
        ),
      ),
    );
  }
}
