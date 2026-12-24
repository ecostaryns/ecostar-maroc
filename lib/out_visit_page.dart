
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'database/database_helper.dart';

const Color ecoGreen = Color(0xFF16733B);
const Color ecoYellow = Color(0xFFF2C230);

class OutVisitPage extends StatefulWidget {
  const OutVisitPage({super.key});

  @override
  State<OutVisitPage> createState() => _OutVisitPageState();
}

class _OutVisitPageState extends State<OutVisitPage> {
  final TextEditingController shopController =
      TextEditingController();

  final TextEditingController bonController =
      TextEditingController();

  final TextEditingController quantityController =
      TextEditingController();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  DateTime selectedDate = DateTime.now();

  XFile? bonImage;

  List<Map<String, dynamic>> visits = [];

  bool isSaving = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadVisits();
  }

  // =====================================
  // تحميل الزيارات
  // =====================================

  Future<void> loadVisits() async {
    try {
      final result =
          await DatabaseHelper.instance.getOutsideVisits();

      if (!mounted) return;

      setState(() {
        visits = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في تحميل الزيارات: $e')),
      );
    }
  }

  // =====================================
  // اختيار صورة البون
  // =====================================

  Future<void> pickImage() async {
    try {
      final picker = ImagePicker();

      final image = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
      );

      if (!mounted) return;

      if (image != null) {
        setState(() {
          bonImage = image;
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر التقاط الصورة'),
        ),
      );
    }
  }

  // =====================================
  // حفظ الصورة داخل التطبيق
  // =====================================

  Future<String?> saveImagePermanently() async {
    if (bonImage == null) return null;

    final directory =
        await getApplicationDocumentsDirectory();

    final imagesDirectory = Directory(
      p.join(directory.path, 'outside_visits'),
    );

    if (!await imagesDirectory.exists()) {
      await imagesDirectory.create(recursive: true);
    }

    final extension = p.extension(bonImage!.path);

    final fileName =
        'bon_${DateTime.now().microsecondsSinceEpoch}$extension';

    final savedPath = p.join(
      imagesDirectory.path,
      fileName,
    );

    await File(bonImage!.path).copy(savedPath);

    return savedPath;
  }

  // =====================================
  // اختيار التاريخ
  // =====================================

  Future<void> selectVisitDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date != null && mounted) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  // =====================================
  // حفظ الزيارة
  // =====================================

  Future<void> saveVisit() async {
    if (isSaving) return;

    if (!formKey.currentState!.validate()) {
      return;
    }

    final quantity = double.tryParse(
      quantityController.text.trim().replaceAll(',', '.'),
    );

    if (quantity == null || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('أدخل كمية صحيحة أكبر من صفر'),
        ),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      final imagePath = await saveImagePermanently();

      final date =
          '${selectedDate.year}-'
          '${selectedDate.month.toString().padLeft(2, '0')}-'
          '${selectedDate.day.toString().padLeft(2, '0')}';

      await DatabaseHelper.instance.addOutsideVisit({
        'client_name': shopController.text.trim(),
        'date': date,
        'quantity': quantity,
        'bon_number': bonController.text.trim(),
        'image_path': imagePath,
      });

      if (!mounted) return;

      shopController.clear();
      bonController.clear();
      quantityController.clear();

      setState(() {
        bonImage = null;
        selectedDate = DateTime.now();
      });

      await loadVisits();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حفظ الزيارة بنجاح'),
          backgroundColor: ecoGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تعذر حفظ الزيارة: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  // =====================================
  // حذف الزيارة
  // =====================================

  Future<void> deleteVisit(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الزيارة'),
        content: const Text(
          'هل تريد حذف هذه الزيارة نهائياً؟',
        ),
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

    if (confirm != true) return;

    try {
      await DatabaseHelper.instance.deleteOutsideVisit(id);

      if (!mounted) return;

      await loadVisits();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حذف الزيارة'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر الحذف: $e')),
      );
    }
  }

  // =====================================
  // عرض صورة البون
  // =====================================

  void showBonImage(String path) {
    final file = File(path);

    if (!file.existsSync()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الصورة غير موجودة'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: InteractiveViewer(
          child: Image.file(file),
        ),
      ),
    );
  }

  @override
  void dispose() {
    shopController.dispose();
    bonController.dispose();
    quantityController.dispose();
    super.dispose();
  }

  // =====================================
  // واجهة التطبيق
  // =====================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الزيارات خارج التوزيع'),
        backgroundColor: ecoGreen,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            // عنوان الصفحة

            const Text(
              'تسجيل زيارة جديدة',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: ecoGreen,
              ),
            ),

            const SizedBox(height: 16),

            // نموذج التسجيل

            Form(
              key: formKey,
              child: Column(
                children: [

                  TextFormField(
                    controller: shopController,
                    decoration: const InputDecoration(
                      labelText: 'اسم المحل أو نقطة الزيارة',
                      prefixIcon: Icon(Icons.store),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'أدخل اسم المحل';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 15),

                  OutlinedButton.icon(
                    onPressed: selectVisitDate,
                    icon: const Icon(Icons.calendar_month),
                    label: Text(
                      'التاريخ: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: bonController,
                    decoration: const InputDecoration(
                      labelText: 'رقم البون',
                      prefixIcon: Icon(Icons.receipt_long),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: quantityController,
                    keyboardType:
                        const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'الكمية المجمعة بالكيلوغرام',
                      suffixText: 'KG',
                      prefixIcon: Icon(Icons.scale),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final quantity = double.tryParse(
                        (value ?? '').trim().replaceAll(',', '.'),
                      );

                      if (quantity == null || quantity <= 0) {
                        return 'أدخل كمية صحيحة';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: pickImage,
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('التقاط صورة البون'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ecoYellow,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.all(14),
                      ),
                    ),
                  ),

                  if (bonImage != null) ...[
                    const SizedBox(height: 12),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(bonImage!.path),
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.contain,
                      ),
                    ),

                    TextButton.icon(
                      onPressed: () {
                        setState(() => bonImage = null);
                      },
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                      ),
                      label: const Text(
                        'إزالة الصورة',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isSaving ? null : saveVisit,
                      icon: isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save),
                      label: Text(
                        isSaving ? 'جارٍ الحفظ...' : 'حفظ الزيارة',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ecoGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(15),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            const Divider(),

            // قائمة الزيارات

            Text(
              'الزيارات المسجلة (${visits.length})',
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: ecoGreen,
              ),
            ),

            const SizedBox(height: 12),

            if (isLoading)
              const Center(
                child: CircularProgressIndicator(),
              )
            else if (visits.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('لا توجد زيارات مسجلة حالياً'),
                ),
              )
            else
              ...visits.map((visit) {
                final imagePath =
                    visit['image_path'] as String?;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: ecoYellow,
                      child: Icon(
                        Icons.store,
                        color: ecoGreen,
                      ),
                    ),

                    title: Text(
                      visit['client_name'] ?? '',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('التاريخ: ${visit['date']}'),
                        Text('رقم البون: ${visit['bon_number'] ?? '-'}'),
                        Text(
                          'الكمية: ${visit['quantity']} KG',
                        ),
                        Text(
                          (visit['synced'] == 1)
                              ? 'تمت المزامنة'
                              : 'في انتظار المزامنة',
                          style: TextStyle(
                            color: visit['synced'] == 1
                                ? ecoGreen
                                : Colors.orange,
                          ),
                        ),
                        if (imagePath != null &&
                            imagePath.isNotEmpty)
                          TextButton.icon(
                            onPressed: () => showBonImage(imagePath),
                            icon: const Icon(Icons.image),
                            label: const Text('عرض صورة البون'),
                          ),
                      ],
                    ),

                    trailing: IconButton(
                      onPressed: () => deleteVisit(
                        visit['id'] as int,
                      ),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
