import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'database/database_helper.dart';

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
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تحميل الزبائن: $e')),
      );
    }
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final image = await imagePicker.pickImage(
        source: source,
        imageQuality: 75,
      );

      if (image != null && mounted) {
        setState(() => bonImage = image);
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر اختيار الصورة: $e')),
      );
    }
  }

  Future<void> showImageOptions() async {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('التقاط صورة بالكاميرا'),
                onTap: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('اختيار صورة من المعرض'),
                onTap: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<String?> saveImageLocally() async {
    if (bonImage == null) return null;

    final appDirectory = await getApplicationDocumentsDirectory();

    final imageDirectory = Directory(
      '${appDirectory.path}/collection_bons',
    );

    if (!await imageDirectory.exists()) {
      await imageDirectory.create(recursive: true);
    }

    final extension = bonImage!.name.contains('.')
        ? bonImage!.name.split('.').last
        : 'jpg';

    final fileName =
        'bon_${DateTime.now().microsecondsSinceEpoch}.$extension';

    final savedFile = await File(bonImage!.path).copy(
      '${imageDirectory.path}/$fileName',
    );

    return savedFile.path;
  }

  Future<void> saveCollection() async {
    if (!formKey.currentState!.validate()) return;

    if (selectedClient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار الزبون')),
      );
      return;
    }

    setState(() => saving = true);

    try {
      final quantityText = quantityController.text
          .trim()
          .replaceAll(',', '.');

      final quantity = double.parse(quantityText);

      final imagePath = await saveImageLocally();

      await DatabaseHelper.instance.addCollection({
        'client_id': selectedClient,
        'quantity': quantity,
        'date': selectedDate.toIso8601String(),
        'bon_number': bonController.text.trim(),
        'image_path': imagePath,
        'notes': notesController.text.trim(),
      });

      if (!mounted) return;

      quantityController.clear();
      bonController.clear();
      notesController.clear();

      setState(() {
        selectedClient = null;
        selectedDate = DateTime.now();
        bonImage = null;
        saving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تسجيل عملية الجمع بنجاح'),
          backgroundColor: ecoGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => saving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء الحفظ: $e')),
      );
    }
  }

  @override
  void dispose() {
    quantityController.dispose();
    bonController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تسجيل عملية جمع'),
          backgroundColor: ecoGreen,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : clients.isEmpty
                ? const Center(
                    child: Text(
                      'لا يوجد زبائن. أضف زبوناً أولاً.',
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(18),
                    child: Form(
                      key: formKey,
                      child: Column(
                        children: [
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
                            validator: (value) =>
                                value == null ? 'اختر الزبون' : null,
                          ),

                          const SizedBox(height: 18),

                          TextFormField(
                            controller: quantityController,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'الكمية بالكيلوغرام (kg)',
                              prefixIcon: Icon(Icons.scale),
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              final number = double.tryParse(
                                (value ?? '')
                                    .trim()
                                    .replaceAll(',', '.'),
                              );

                              if (number == null || !number.isFinite ||
                                  number <= 0) {
                                return 'أدخل كمية صحيحة بالكيلوغرام';
                              }

                              return null;
                            },
                          ),

                          const SizedBox(height: 18),

                          TextFormField(
                            controller: bonController,
                            decoration: const InputDecoration(
                              labelText: 'رقم البون (اختياري)',
                              prefixIcon: Icon(Icons.receipt_long),
                              border: OutlineInputBorder(),
                            ),
                          ),

                          const SizedBox(height: 18),

                          TextFormField(
                            controller: notesController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'ملاحظات (اختياري)',
                              prefixIcon: Icon(Icons.notes),
                              border: OutlineInputBorder(),
                            ),
                          ),

                          const SizedBox(height: 18),

                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: saving
                                  ? null
                                  : () async {
                                      final date =
                                          await showDatePicker(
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
                                    },
                              icon: const Icon(Icons.calendar_month),
                              label: Text(
                                'التاريخ: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                              ),
                            ),
                          ),

                          const SizedBox(height: 18),

                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed:
                                  saving ? null : showImageOptions,
                              icon: const Icon(Icons.camera_alt),
                              label: const Text(
                                'إرفاق صورة البون (اختياري)',
                              ),
                            ),
                          ),

                          if (bonImage != null) ...[
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                File(bonImage!.path),
                                height: 190,
                                width: double.infinity,
                                fit: BoxFit.contain,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: saving
                                  ? null
                                  : () {
                                      setState(() => bonImage = null);
                                    },
                              icon: const Icon(Icons.delete_outline),
                              label: const Text('إزالة الصورة'),
                            ),
                          ],

                          const SizedBox(height: 25),

                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton.icon(
                              onPressed:
                                  saving ? null : saveCollection,
                              icon: const Icon(Icons.save),
                              label: Text(
                                saving
                                    ? 'جارٍ الحفظ...'
                                    : 'حفظ عملية الجمع',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ecoGreen,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }
}
