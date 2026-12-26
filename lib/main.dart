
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
        page = RapportPage();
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
        'الزبائن والمحلات',
        Icons.storefront,
        ecoYellow,
      ),
      MenuItemData(
        'تسجيل عملية جمع',
        Icons.add_circle_outline,
        ecoGreen,
      ),
      MenuItemData(
        'الزيارات خارج التوزيع',
        Icons.event_available,
        ecoGreen,
      ),
      MenuItemData(
        'نقط الزيارة',
        Icons.location_on_outlined,
        ecoYellow,
      ),
      MenuItemData(
        'التقارير والإحصائيات',
        Icons.bar_chart,
        ecoYellow,
      ),
      MenuItemData(
        'سجل العمليات',
        Icons.history,
        ecoGreen,
      ),
      MenuItemData(
        'الإعدادات',
        Icons.settings,
        ecoYellow,
      ),
      MenuItemData(
        'المزامنة مع Firebase',
        Icons.cloud_sync,
        ecoGreen,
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
          actions: [
            IconButton(
              tooltip: 'المزامنة',
              onPressed: () {
                openPage(context, 'المزامنة مع Firebase');
              },
              icon: const Icon(Icons.cloud_sync),
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                // صورة تصميم الصفحة الرئيسية
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/images/ecostar_home_design.png',
                    width: double.infinity,
                    height: 220,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox(
                        height: 180,
                        child: Center(
                          child: Icon(
                            Icons.eco,
                            size: 75,
                            color: ecoGreen,
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // رسالة الترحيب
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 12,
                  ),
                  decoration: BoxDecoration(
                    color: ecoGreen,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    children: [
                      Text(
                        'مرحباً بك في تطبيق Ecostar Maroc',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'نظام تدبير ومتابعة جمع الزيوت المستعملة',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                const Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'القائمة الرئيسية',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: ecoGreen,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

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
                  width: double.infinity,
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

                const SizedBox(height: 15),

                const Text(
                  'ECOSTAR MAROC',
                  style: TextStyle(
                    color: ecoGreen,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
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
              CircleAvatar(
                radius: 27,
                backgroundColor: color.withOpacity(0.13),
                child: Icon(
                  icon,
                  size: 30,
                  color: color,
                ),
              ),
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
      final results = await Future.wait([
        DatabaseHelper.instance.getCollections(),
        DatabaseHelper.instance.getOutsideVisits(),
      ]);

      if (!mounted) return;

      setState(() {
        collections = results[0];
        outsideVisits = results[1];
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
