
import 'package:flutter/material.dart';
import 'database/database_helper.dart';

class RapportPage extends StatefulWidget {
  const RapportPage({super.key});

  @override
  State<RapportPage> createState() => _RapportPageState();
}

class _RapportPageState extends State<RapportPage> {
  List<Map<String, dynamic>> collections = [];
  List<Map<String, dynamic>> clients = [];

  bool loading = true;

  double totalQuantity = 0;
  int totalCollections = 0;
  int totalClients = 0;

  @override
  void initState() {
    super.initState();
    loadReports();
  }

  Future<void> loadReports() async {
    final db = DatabaseHelper.instance;

    final collectionData = await db.getCollections();
    final clientData = await db.getClients();

    double total = 0;

    for (var item in collectionData) {
      total += (item['quantity'] as num).toDouble();
    }

    if (!mounted) return;

    setState(() {
      collections = collectionData;
      clients = clientData;
      totalQuantity = total;
      totalCollections = collectionData.length;
      totalClients = clientData.length;
      loading = false;
    });
  }

  Widget statCard(String title, String value, IconData icon) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 32, color: Colors.green),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontSize: 13)),
                  const SizedBox(height: 6),
                  Text(value,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التقارير والإحصائيات'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                loading = true;
              });
              loadReports();
            },
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadReports,
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  statCard(
                    'إجمالي الزيت المجمع',
                    '${totalQuantity.toStringAsFixed(2)} لتر',
                    Icons.water_drop,
                  ),
                  statCard(
                    'عدد عمليات الجمع',
                    '$totalCollections',
                    Icons.receipt_long,
                  ),
                  statCard(
                    'عدد الزبائن',
                    '$totalClients',
                    Icons.people,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'تفاصيل عمليات الجمع',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (collections.isEmpty)
                    const Center(
                      child: Text('لا توجد عمليات جمع مسجلة'),
                    ),
                  ...collections.map((item) {
                    return Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.local_shipping,
                          color: Colors.green,
                        ),
                        title: Text(
                          item['client_name']?.toString() ??
                              'زبون غير معروف',
                        ),
                        subtitle: Text(
                          'التاريخ: ${item['date']}',
                        ),
                        trailing: Text(
                          '${item['quantity']} لتر',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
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

