import 'package:flutter/material.dart';

import 'clients_page.dart';
import 'collection_page.dart';
import 'visit_points_page.dart';
import 'out_visit_page.dart';
import 'reports_page.dart';
import 'settings_page.dart';
import 'about_page.dart';
import 'database/database_helper.dart';
import 'splash_screen.dart';

const Color ecoGreen = Color(0xFF16733B);
const Color ecoDarkGreen = Color(0xFF10552D);
const Color ecoYellow = Color(0xFFF2C230);
const Color ecoBackground = Color(0xFFF4F7F4);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EcostarApp());
}

class EcostarApp extends StatelessWidget {
  const EcostarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ecostar Maroc',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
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
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: SplashScreen(
          nextPage: HomePage(),
        ),
      ),
    );
  }
}

// =====================================
// الصفحة الرئيسية
// =====================================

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
          builder: (dialogContext) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Row(
              children: [
                Icon(Icons.cloud_sync, color: ecoGreen),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'المزامنة مع Firebase',
                    style: TextStyle(fontSize: 17),
                  ),
                ),
              ],
            ),
            content: const Text(
              'المزامنة السحابية تحتاج إلى إكمال إعداد Firebase. '
              'بياناتك الحالية محفوظة محلياً على الهاتف.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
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
        Icons.storefront_rounded,
        ecoYellow,
      ),
      MenuItemData(
        'تسجيل عملية جمع',
        Icons.local_shipping_rounded,
        ecoGreen,
      ),
      MenuItemData(
        'الزيارات خارج التوزيع',
        Icons.event_available_rounded,
        ecoGreen,
      ),
      MenuItemData(
        'نقط الزيارة',
        Icons.location_on_rounded,
        ecoYellow,
      ),
      MenuItemData(
        'التقارير والإحصائيات',
        Icons.bar_chart_rounded,
        ecoYellow,
      ),
      MenuItemData(
        'سجل العمليات',
        Icons.history_rounded,
        ecoGreen,
      ),
      MenuItemData(
        'الإعدادات',
        Icons.settings_rounded,
        ecoYellow,
      ),
      MenuItemData(
        'المزامنة مع Firebase',
        Icons.cloud_sync_rounded,
        ecoGreen,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _buildHeader(context),
            ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Container(
                      width: 5,
                      height: 25,
                      decoration: BoxDecoration(
                        color: ecoYellow,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    const SizedBox(width: 9),
                    const Text(
                      'القائمة الرئيسية',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: ecoDarkGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = menuItems[index];

                    return MenuCard(
                      title: item.title,
                      icon: item.icon,
                      color: item.color,
                      onTap: () => openPage(context, item.title),
                    );
                  },
                  childCount: menuItems.length,
                ),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.22,
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                child: _buildAboutButton(context),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 30),
                child: _buildFooter(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // رأس الصفحة
  // =====================================

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 27),
      decoration: const BoxDecoration(
        color: ecoGreen,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.eco_rounded,
                color: ecoYellow,
                size: 29,
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'ECOSTAR MAROC',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.3,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'المزامنة',
                onPressed: () {
                  openPage(context, 'المزامنة مع Firebase');
                },
                icon: const Icon(
                  Icons.cloud_sync_rounded,
                  color: Colors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              Container(
                width: 78,
                height: 78,
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(21),
                ),
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) {
                    return const Icon(
                      Icons.eco,
                      color: ecoGreen,
                      size: 48,
                    );
                  },
                ),
              ),

              const SizedBox(width: 15),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مرحباً بك في تطبيقنا',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 7),
                    Text(
                      'نظام تدبير ومتابعة جمع الزيوت المستعملة',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    SizedBox(height: 11),
                    Row(
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          color: ecoYellow,
                          size: 16,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'حماية البيئة وتثمين النفايات',
                          style: TextStyle(
                            color: ecoYellow,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =====================================
  // زر حول التطبيق
  // =====================================

  Widget _buildAboutButton(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: () => openPage(context, 'حول التطبيق'),
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: 15,
            horizontal: 17,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: ecoGreen.withOpacity(0.12),
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: ecoGreen,
              ),
              SizedBox(width: 10),
              Text(
                'حول التطبيق',
                style: TextStyle(
                  color: ecoGreen,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              SizedBox(width: 8),
              Icon(
                Icons.arrow_back_ios_new,
                color: ecoGreen,
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================
  // أسفل الصفحة
  // =====================================

  Widget _buildFooter() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: ecoDarkGreen,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.nature_rounded,
                color: ecoYellow,
                size: 34,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'معاً من أجل بيئة نظيفة ومستقبل مستدام',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 17),
        const Text(
          'ECOSTAR MAROC',
          style: TextStyle(
            color: ecoGreen,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'إدارة جمع وتثمين الزيوت المستعملة',
          style: TextStyle(
            color: Colors.black54,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

// =====================================
// بيانات القائمة
// =====================================

class MenuItemData {
  final String title;
  final IconData icon;
  final Color color;

  MenuItemData(this.title, this.icon, this.color);
}

// =====================================
// بطاقة القائمة
// =====================================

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
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 2,
      shadowColor: ecoGreen.withOpacity(0.10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: ecoGreen.withOpacity(0.07),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 57,
                height: 57,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.13),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 30,
                ),
              ),
              const SizedBox(height: 11),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF26372C),
                  fontSize: 13,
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
