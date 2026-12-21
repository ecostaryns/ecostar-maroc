import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

const Color ecoGreen = Color(0xFF16733B);
const Color ecoYellow = Color(0xFFF2C230);

class OutVisitPage extends StatefulWidget {
  const OutVisitPage({super.key});

  @override
  State<OutVisitPage> createState() => _OutVisitPageState();
}

class _OutVisitPageState extends State<OutVisitPage> {
  final TextEditingController shopController = TextEditingController();
  final TextEditingController bonController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();

  DateTime selectedDate = DateTime.now();
  XFile? bonImage;

  Future<void> pickImage() async {
    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );

    if (image != null) {
      setState(() {
        bonImage = image;
      });
    }
  }

  @override
  void dispose() {
    shopController.dispose();
    bonController.dispose();
    quantityController.dispose();
    super.dispose();
  }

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
          children: [
            TextField(
              controller: shopController,
              decoration: const InputDecoration(
                labelText: 'اسم المحل أو نقطة الزيارة',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            OutlinedButton.icon(
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );

                if (date != null) {
                  setState(() => selectedDate = date);
                }
              },
              icon: const Icon(Icons.calendar_month),
              label: Text(
                'التاريخ: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: bonController,
              decoration: const InputDecoration(
                labelText: 'رقم البون',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'الكمية المجمعة',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: pickImage,
                icon: const Icon(Icons.camera_alt),
                label: const Text('إرفاق صورة البون'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ecoYellow,
                  foregroundColor: Colors.black,
                ),
              ),
            ),

            if (bonImage != null)
              Padding(
                padding: const EdgeInsets.all(10),
                child: Text('تم اختيار الصورة: ${bonImage!.name}'),
              ),
          ],
        ),
      ),
    );
  }
}
