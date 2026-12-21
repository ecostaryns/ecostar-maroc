
import 'package:flutter/material.dart';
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

  List<Map<String, dynamic>> clients = [];
  int? selectedClient;
  DateTime selectedDate = DateTime.now();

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
    }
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
      await DatabaseHelper.instance.addCollection({
        'client_id': selectedClient,
        'quantity': double.parse(quantityController.text),
        'date': selectedDate.toIso8601String(),
        'bon_number': bonController.text.trim(),
      });

      if (!mounted) return;

      quantityController.clear();
      bonController.clear();

      setState(() {
        selectedClient = null;
        selectedDate = DateTime.now();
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
                            child: Text(client['name'].toString()),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => selectedClient = value);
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
                          labelText: 'الكمية باللتر',
                          prefixIcon: Icon(Icons.water_drop),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          final number =
                              double.tryParse(value ?? '');
                          if (number == null || number <= 0) {
                            return 'أدخل كمية صحيحة';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),

                      TextFormField(
                        controller: bonController,
                        decoration: const InputDecoration(
                          labelText: 'رقم البون',
                          prefixIcon: Icon(Icons.receipt_long),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 18),

                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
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
                      ),
                      const SizedBox(height: 25),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: saving ? null : saveCollection,
                          icon: const Icon(Icons.save),
                          label: Text(
                            saving ? 'جارٍ الحفظ...' : 'حفظ عملية الجمع',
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
