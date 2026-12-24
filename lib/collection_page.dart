
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'database/database_helper.dart';
import 'clients_page.dart';

const Color ecoGreen = Color(0xFF16733B);
const Color ecoYellow = Color(0xFFF2C230);

class CollectionPage extends StatefulWidget {
  const CollectionPage({super.key});

  @override
  State<CollectionPage> createState() => _CollectionPageState();
}

class _CollectionPageState extends State<CollectionPage> {
  final formKey = GlobalKey<FormState>();

  final quantityController = TextEditingController();
  final bonController = TextEditingController();
  final notesController = TextEditingController();

  final ImagePicker imagePicker = ImagePicker();

  List<Map<String, dynamic>> clients = [];

  int? selectedClient;
  DateTime selectedDate = DateTime.now();
  XFile? bonImage;

  bool loading = true;
  bool saving = false;
  String? loadError;

  @override
  void initState() {
    super.initState();
    loadClients();
  }

  // =========================================
  // تحميل الزبائن
  // =========================================

  Future<void> loadClients() async {
    if (mounted) {
      setState(() {
        loading = true;
        loadError = null;
      });
    }

    try {
      final data = await DatabaseHelper.instance.getClients();

      if (!mounted) return;

      setState(() {
        clients = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        loadError = e.toString();
      });
    }
  }

  // =========================================
  // اختيار الصورة
  // =========================================

  Future<void> pickImage(ImageSource source) async {
    try {
      final image = await imagePicker.pickImage(
        source: source,
        imageQuality: 75,
        maxWidth: 1600,
        maxHeight: 1600,
      );

      if (image != null && mounted) {
        setState(() {
          bonImage = image;
        });
      }
    } catch (e) {
      if (!mounted) return;

      showMessage('تعذر اختيار الصورة: $e');
    }
  }

  Future<void> showImageOptions() async {
    await showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.camera_alt,
                  color: ecoGreen,
                ),
                title: const Text('التقاط صورة بالكاميرا'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library,
                  color: ecoGreen,
                ),
                title: const Text('اختيار صورة من المعرض'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // =========================================
  // حفظ الصورة داخل التطبيق
  // =========================================

  Future<String?> saveImageLocally() async {
    if (bonImage == null) return null;

    final appDirectory =
        await getApplicationDocumentsDirectory();

    final imageDirectory = Directory(
      '${appDirectory.path}/collection_bons',
    );

    if (!await imageDirectory.exists()) {
      await imageDirectory.create(recursive: true);
    }

    final originalName = bonImage!.name;

    final extension = originalName.contains('.')
        ? originalName.split('.').last.toLowerCase()
        : 'jpg';

    final fileName =
        'bon_${DateTime.now().microsecondsSinceEpoch}.$extension';

    final destination = '${imageDirectory.path}/$fileName';

    final savedFile = await File(bonImage!.path).copy(
      destination,
    );

    return savedFile.path;
  }

  // =========================================
  // حذف صورة عند فشل تسجيل العملية
  // =========================================

  Future<void> deleteTemporaryImage(String? path) async {
    if (path == null || path.isEmpty) return;

    try {
      final file = File(path);

      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // لا نوقف التطبيق بسبب خطأ حذف الصورة.
    }
  }

  // =========================================
  // الرسائل
  // =========================================

  void showMessage(String message, {bool success = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? ecoGreen : Colors.red.shade700,
      ),
    );
  }

  // =========================================
  // تسجيل عملية الجمع
  // =========================================

  Future<void> saveCollection() async {
    if (saving) return;

    if (!formKey.currentState!.validate()) return;

    if (selectedClient == null) {
      showMessage('يرجى اختيار الزبون');
      return;
    }

    final quantityText = quantityController.text
        .trim()
        .replaceAll(',', '.');

    final quantity = double.tryParse(quantityText);

    if (quantity == null || !quantity.isFinite || quantity <= 0) {
      showMessage('الكمية غير صحيحة');
      return;
    }

    setState(() {
      saving = true;
    });

    String? savedImagePath;
    bool databaseSaved = false;

    try {
      // حفظ الصورة أولاً

      savedImagePath = await saveImageLocally();

      // تسجيل العملية في قاعدة البيانات

      await DatabaseHelper.instance.addCollection({
        'client_id': selectedClient,
        'quantity': quantity,
        'date': DateTime(
          selectedDate.year,
          selectedDate.month,
          selectedDate.day,
        ).toIso8601String(),
        'bon_number': bonController.text.trim().isEmpty
            ? null
            : bonController.text.trim(),
        'image_path': savedImagePath,
        'notes': notesController.text.trim().isEmpty
            ? null
            : notesController.text.trim(),
      });

      databaseSaved = true;

      if (!mounted) return;

      // إعادة النموذج إلى حالته الأولى

      formKey.currentState!.reset();

      quantityController.clear();
      bonController.clear();
      notesController.clear();

      setState(() {
        selectedClient = null;
        selectedDate = DateTime.now();
        bonImage = null;
        saving = false;
      });

      showMessage(
        'تم تسجيل عملية الجمع بنجاح',
        success: true,
      );
    } catch (e) {
      // حذف الصورة إذا فشل تسجيل العملية

      if (!databaseSaved) {
        await deleteTemporaryImage(savedImagePath);
      }

      if (!mounted) return;

      setState(() {
        saving = false;
      });

      showMessage('حدث خطأ أثناء الحفظ: $e');
    }
  }

  // =========================================
  // تنسيق التاريخ
  // =========================================

  String get formattedDate {
    return '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}';
  }

  // =========================================
  // اختيار التاريخ
  // =========================================

  Future<void> selectDate() async {
    if (saving) return;

    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'اختر تاريخ عملية الجمع',
      confirmText: 'تأكيد',
      cancelText: 'إلغاء',
    );

    if (date != null && mounted) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  // =========================================
  // الانتقال إلى الزبائن
  // =========================================

  Future<void> openClientsPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ClientsPage(),
      ),
    );

    if (mounted) {
      await loadClients();
    }
  }

  // =========================================
  // إغلاق الصفحة
  // =========================================

  @override
  void dispose() {
    quantityController.dispose();
    bonController.dispose();
    notesController.dispose();

    super.dispose();
  }

  // =========================================
  // الواجهة
  // =========================================

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,

      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'تسجيل عملية جمع',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: ecoGreen,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),

        body: loading
            ? const Center(
                child: CircularProgressIndicator(
                  color: ecoGreen,
                ),
              )

            : loadError != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 55,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'تعذر تحميل الزبائن',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(loadError!),
                          const SizedBox(height: 18),
                          ElevatedButton.icon(
                            onPressed: loadClients,
                            icon: const Icon(Icons.refresh),
                            label: const Text('إعادة المحاولة'),
                          ),
                        ],
                      ),
                    ),
                  )

                : clients.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(25),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.store_outlined,
                                size: 65,
                                color: ecoGreen,
                              ),
                              const SizedBox(height: 15),
                              const Text(
                                'لا يوجد زبائن مسجلون',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'يجب إضافة زبون أولاً لتسجيل عملية الجمع.',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton.icon(
                                onPressed: openClientsPage,
                                icon: const Icon(Icons.add),
                                label: const Text('إضافة زبون'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ecoGreen,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )

                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(18),

                        child: Form(
                          key: formKey,

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // معلومات الزبون

                              const Text(
                                'معلومات الزبون',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: ecoGreen,
                                ),
                              ),

                              const SizedBox(height: 12),

                              DropdownButtonFormField<int>(
                                value: selectedClient,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'الزبون أو المحل',
                                  prefixIcon: Icon(Icons.store),
                                  border: OutlineInputBorder(),
                                ),
                                items: clients.map((client) {
                                  return DropdownMenuItem<int>(
                                    value: client['id'] as int,
                                    child: Text(
                                      client['name'].toString(),
                                    ),
                                  );
                                }).toList(),
                                onChanged: saving
                                    ? null
                                    : (value) {
                                        setState(() {
                                          selectedClient = value;
                                        });
                                      },
                                validator: (value) {
                                  return value == null
                                      ? 'اختر الزبون'
                                      : null;
                                },
                              ),

                              const SizedBox(height: 22),

                              // معلومات الجمع

                              const Text(
                                'معلومات عملية الجمع',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: ecoGreen,
                                ),
                              ),

                              const SizedBox(height: 12),

                              TextFormField(
                                controller: quantityController,
                                enabled: !saving,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                  signed: false,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'الكمية بالكيلوغرام (kg)',
                                  prefixIcon: Icon(Icons.scale),
                                  border: OutlineInputBorder(),
                                  helperText: 'مثال: 25.5',
                                ),
                                validator: (value) {
                                  final number = double.tryParse(
                                    (value ?? '')
                                        .trim()
                                        .replaceAll(',', '.'),
                                  );

                                  if (number == null ||
                                      !number.isFinite ||
                                      number <= 0) {
                                    return 'أدخل كمية صحيحة بالكيلوغرام';
                                  }

                                  return null;
                                },
                              ),

                              const SizedBox(height: 18),

                              TextFormField(
                                controller: bonController,
                                enabled: !saving,
                                decoration: const InputDecoration(
                                  labelText: 'رقم البون (اختياري)',
                                  prefixIcon: Icon(Icons.receipt_long),
                                  border: OutlineInputBorder(),
                                ),
                              ),

                              const SizedBox(height: 18),

                              // التاريخ

                              OutlinedButton.icon(
                                onPressed: saving ? null : selectDate,
                                icon: const Icon(Icons.calendar_month),
                                label: Text('تاريخ الجمع: $formattedDate'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: ecoGreen,
                                  padding: const EdgeInsets.all(15),
                                ),
                              ),

                              const SizedBox(height: 22),

                              // الصورة

                              const Text(
                                'صورة البون',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: ecoGreen,
                                ),
                              ),

                              const SizedBox(height: 12),

                              OutlinedButton.icon(
                                onPressed: saving ? null : showImageOptions,
                                icon: const Icon(Icons.camera_alt),
                                label: const Text(
                                  'إرفاق صورة البون (اختياري)',
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.all(15),
                                  foregroundColor: ecoGreen,
                                ),
                              ),

                              if (bonImage != null) ...[
                                const SizedBox(height: 14),

                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(
                                    File(bonImage!.path),
                                    height: 200,
                                    width: double.infinity,
                                    fit: BoxFit.contain,
                                    errorBuilder: (
                                      context,
                                      error,
                                      stackTrace,
                                    ) {
                                      return const Padding(
                                        padding: EdgeInsets.all(20),
                                        child: Text(
                                          'تعذر عرض الصورة',
                                        ),
                                      );
                                    },
                                  ),
                                ),

                                TextButton.icon(
                                  onPressed: saving
                                      ? null
                                      : () {
                                          setState(() {
                                            bonImage = null;
                                          });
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

                              const SizedBox(height: 22),

                              // الملاحظات

                              const Text(
                                'ملاحظات إضافية',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: ecoGreen,
                                ),
                              ),

                              const SizedBox(height: 12),

                              TextFormField(
                                controller: notesController,
                                enabled: !saving,
                                maxLines: 3,
                                decoration: const InputDecoration(
                                  labelText: 'ملاحظات (اختياري)',
                                  prefixIcon: Icon(Icons.notes),
                                  border: OutlineInputBorder(),
                                  alignLabelWithHint: true,
                                ),
                              ),

                              const SizedBox(height: 28),

                              // زر الحفظ

                              SizedBox(
                                height: 54,
                                child: ElevatedButton.icon(
                                  onPressed:
                                      saving ? null : saveCollection,
                                  icon: saving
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
                                    saving
                                        ? 'جارٍ الحفظ...'
                                        : 'حفظ عملية الجمع',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: ecoGreen,
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor:
                                        Colors.grey.shade400,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
      ),
    );
  }
}
