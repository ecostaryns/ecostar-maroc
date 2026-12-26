
import 'package:flutter/material.dart';
import 'database/database_helper.dart';

const Color ecoGreen = Color(0xFF16733B);
const Color ecoYellow = Color(0xFFF2C230);

class RapportPage extends StatefulWidget {
  const RapportPage({super.key});

  @override
  State<RapportPage> createState() => _RapportPageState();
}

class _RapportPageState extends State<RapportPage> {
  List<Map<String, dynamic>> collections = [];
  List<Map<String, dynamic>> clients = [];

  bool loading = true;
  String? errorMessage;

  double totalQuantity = 0;
  int totalCollections = 0;
  int totalClients = 0;

  @override
  void initState() {
    super.initState();
    loadReports();
  }

  Future<void> loadReports() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final db = DatabaseHelper.instance;

      final collectionData = await db.getCollections();
      final clientData = await db.getClients();

      double total = 0;

      for (final item in collectionData) {
        total += (item['quantity'] as num?)?.toDouble() ?? 0;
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
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        errorMessage = 'تعذر تحميل التقارير: $e';
      });
    }
  }

  Widget statCard(String title, String value, IconData icon) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: ecoGreen.withOpacity(0.12),
              child: Icon(icon, color: ecoGreen),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: ecoGreen,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget collectionCard(Map<String, dynamic> item) {
    final name =
        item['client_name']?.toString() ?? 'زبون غير معروف';

    final date = item['date']?.toString() ?? '';
    final quantity = item['quantity'] ?? 0;

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const Icon(
          Icons.local_shipping,
          color: ecoGreen,
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('التاريخ: $date'),
        trailing: Text(
          '$quantity KG',
          style: const TextStyle(
            color: ecoGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('التقارير والإحصائيات'),
          actions: [
            IconButton(
              onPressed: loading ? null : loadReports,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: loading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            errorMessage!,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: loadReports,
                            child: const Text('إعادة المحاولة'),
                          ),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: loadReports,
                    child: ListView(
                      padding: const EdgeInsets.all(12),
                      children: [
                        statCard(
                          'إجمالي الزيت المجمع',
                          '${totalQuantity.toStringAsFixed(2)} KG',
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
                            color: ecoGreen,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (collections.isEmpty)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: Text(
                                'لا توجد عمليات جمع مسجلة',
                              ),
                            ),
                          ),
                        ...collections.map(collectionCard),
                      ],
                    ),
                  ),
      ),
    );
  }
}
