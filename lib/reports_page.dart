
import 'package:flutter/material.dart';

import 'clients_page.dart';
import 'collection_page.dart';
import 'visit_points_page.dart';
import 'out_visit_page.dart';
import 'reports_page.dart';
import 'settings_page.dart';
import 'about_page.dart';
import 'database/database_helper.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EcostarApp());
}

const Color ecoGreen = Color(0xFF16733B);
const Color ecoYellow = Color(0xFFF2C230);
const Color ecoBackground = Color(0xFFF4F7F4);

class EcostarApp extends StatelessWidget {
  const EcostarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ecostar Maroc',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: ecoGreen,
          primary: ecoGreen,
        ),
        scaffoldBackgroundColor: ecoBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: ecoGreen,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void openPage(BuildContext context, String title) {
    Widget? page;

    switch (title) {
      case 'تسجيل عملية جمع':
        page = const CollectionPage();
        break;

      case 'الزبائن والمحلات':
        page = const ClientsPage();
        break;

      case 'نقط الزيارة':
        page = const VisitPointsPage();
        break;

      case 'الزيارات خارج التوزيع':
        page = const OutVisitPage();
        break;

      case 'سجل العمليات':
        page = const HistoryPage();
        break;

      case 'التقارير والإحصائيات':
        page = const RapportPage();
        break;

      case 'الإعدادات':
        page = const SettingsPage();
        break;

      case 'حول التطبيق':
        page = const AboutPage();
        break;

      case 'المزامنة مع Firebase':
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('المزامنة مع Firebase'),
            content: const Text(
              'المزامنة السحابية تحتاج إلى إكمال إعداد Firebase. '
              'بياناتك الحالية محفوظة محلياً على الهاتف.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('حسناً'),
              ),
            ],
          ),
        );
        return;
    }

    if (page != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => page!),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final menuItems = [
      MenuItemData(
        'تسجيل عملية جمع',
        Icons.add_circle_outline,
        ecoGreen,
      ),
      MenuItemData(
        'الزبائن والمحلات',
        Icons.storefront,
        ecoYellow,
      ),
      MenuItemData(
        'نقط الزيارة',
        Icons.location_on_outlined,
        ecoYellow,
      ),
      MenuItemData(
        'الزيارات خارج التوزيع',
        Icons.event_available,
        ecoGreen,
      ),
      MenuItemData(
        'سجل العمليات',
        Icons.history,
        ecoGreen,
      ),
      MenuItemData(
        'التقارير والإحصائيات',
        Icons.bar_chart,
        ecoYellow,
      ),
      MenuItemData(
        'المزامنة مع Firebase',
        Icons.cloud_sync,
        ecoGreen,
      ),
      MenuItemData(
        'الإعدادات',
        Icons.settings,
        ecoYellow,
      ),
      MenuItemData(
        'حول التطبيق',
        Icons.info_outline,
        ecoGreen,
      ),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'ECOSTAR MAROC',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/images/logo.png',
                        height: 115,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.eco,
                            size: 75,
                            color: ecoGreen,
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'مرحباً بك في تطبيق Ecostar Maroc',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: ecoGreen,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'نظام تدبير ومتابعة جمع الزيوت المستعملة',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'معاً من أجل بيئة أفضل',
                        style: TextStyle(
                          color: ecoGreen,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                const Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'القائمة الرئيسية',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: ecoGreen,
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: menuItems.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.15,
                  ),
                  itemBuilder: (context, index) {
                    final item = menuItems[index];

                    return MenuCard(
                      title: item.title,
                      icon: item.icon,
                      color: item.color,
                      onTap: () => openPage(context, item.title),
                    );
                  },
                ),

                const SizedBox(height: 18),

                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: ecoGreen,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.eco,
                        color: ecoYellow,
                        size: 30,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'حماية البيئة وتثمين النفايات من أجل تنمية مستدامة',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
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

class MenuItemData {
  final String title;
  final IconData icon;
  final Color color;

  MenuItemData(this.title, this.icon, this.color);
}

class MenuCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const MenuCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 39, color: color),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================
// سجل عمليات الجمع والزيارات الخارجية
// =====================================

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<Map<String, dynamic>> collections = [];
  List<Map<String, dynamic>> outsideVisits = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    if (mounted) {
      setState(() => isLoading = true);
    }

    try {
      final collectionData =
          await DatabaseHelper.instance.getCollections();

      final outsideData =
          await DatabaseHelper.instance.getOutsideVisits();

      if (!mounted) return;

      setState(() {
        collections = collectionData;
        outsideVisits = outsideData;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تعذر تحميل السجل: $e'),
        ),
      );
    }
  }

  Widget historyCard(
    Map<String, dynamic> item,
    bool isOutside,
  ) {
    final name =
        item['client_name']?.toString() ?? 'غير محدد';

    final quantity = item['quantity'] ?? 0;
    final date = item['date']?.toString() ?? '';
    final bon = item['bon_number']?.toString() ?? '';

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isOutside
              ? ecoYellow.withOpacity(0.2)
              : ecoGreen.withOpacity(0.15),
          child: Icon(
            isOutside
                ? Icons.event_available
                : Icons.local_shipping,
            color: ecoGreen,
          ),
        ),
        title: Text(
          name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          '${isOutside ? 'زيارة خارج التوزيع' : 'عملية جمع'}\n'
          'التاريخ: $date'
          '${bon.isNotEmpty ? '\nرقم البون: $bon' : ''}',
        ),
        isThreeLine: true,
        trailing: Text(
          '${quantity} KG',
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
          title: const Text('سجل العمليات'),
          actions: [
            IconButton(
              onPressed: loadHistory,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : RefreshIndicator(
                onRefresh: loadHistory,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      'عمليات الجمع (${collections.length})',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: ecoGreen,
                      ),
                    ),

                    const SizedBox(height: 10),

                    if (collections.isEmpty)
                      const Text('لا توجد عمليات جمع مسجلة'),

                    ...collections.map(
                      (item) => historyCard(item, false),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      'الزيارات خارج التوزيع (${outsideVisits.length})',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: ecoGreen,
                      ),
                    ),

                    const SizedBox(height: 10),

                    if (outsideVisits.isEmpty)
                      const Text('لا توجد زيارات خارج التوزيع'),

                    ...outsideVisits.map(
                      (item) => historyCard(item, true),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
