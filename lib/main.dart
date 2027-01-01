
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

const Color ecoGreen = Color(0xFF07852E);
const Color ecoDarkGreen = Color(0xFF075C2C);
const Color ecoYellow = Color(0xFFFFC900);
const Color ecoBackground = Color(0xFFF4F7F2);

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
        scaffoldBackgroundColor: ecoBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: ecoGreen,
          primary: ecoGreen,
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: SplashScreen(nextPage: HomePage()),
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
          builder: (context) => AlertDialog(
            title: const Text('المزامنة مع Firebase'),
            content: const Text(
              'بياناتك الحالية محفوظة محلياً على الهاتف. '
              'تأكد من إكمال إعداد Firebase لتفعيل المزامنة السحابية.',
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

  final List<MenuItemData> items = const [
    MenuItemData(
      'الزبائن والمحلات',
      Icons.store_rounded,
      ecoYellow,
    ),
    MenuItemData(
      'تسجيل عملية جمع',
      Icons.assignment_turned_in_rounded,
      ecoGreen,
    ),
    MenuItemData(
      'نقط الزيارة',
      Icons.location_on_rounded,
      ecoYellow,
    ),
    MenuItemData(
      'الزيارات خارج التوزيع',
      Icons.route_rounded,
      ecoGreen,
    ),
    MenuItemData(
      'سجل العمليات',
      Icons.history_rounded,
      ecoGreen,
    ),
    MenuItemData(
      'التقارير والإحصائيات',
      Icons.trending_up_rounded,
      ecoYellow,
    ),
    MenuItemData(
      'المزامنة مع Firebase',
      Icons.cloud_upload_rounded,
      ecoYellow,
    ),
    MenuItemData(
      'الإعدادات',
      Icons.settings_rounded,
      ecoGreen,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            children: [
              Container(
                color: ecoGreen,
                padding: const EdgeInsets.all(25),
                child: const Column(
                  children: [
                    Icon(Icons.eco, color: Colors.white, size: 55),
                    SizedBox(height: 10),
                    Text(
                      'Ecostar Maroc',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              ...items.map(
                (item) => ListTile(
                  leading: Icon(item.icon, color: item.color),
                  title: Text(item.title),
                  onTap: () {
                    Navigator.pop(context);
                    openPage(context, item.title);
                  },
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.info, color: ecoGreen),
                title: const Text('حول التطبيق'),
                onTap: () {
                  Navigator.pop(context);
                  openPage(context, 'حول التطبيق');
                },
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        bottom: true,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Builder(
                builder: (context) => _topBar(context),
              ),
            ),
            SliverToBoxAdapter(child: _brandSection()),
            SliverToBoxAdapter(child: _welcomeBanner()),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = items[index];
                    return MenuCard(
                      title: item.title,
                      icon: item.icon,
                      color: item.color,
                      onTap: () => openPage(context, item.title),
                    );
                  },
                  childCount: items.length,
                ),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 118,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                child: _aboutButton(context),
              ),
            ),
            SliverToBoxAdapter(child: _footer()),
          ],
        ),
      ),
    );
  }

  // الشريط العلوي
  Widget _topBar(BuildContext context) {
    return Container(
      height: 66,
      color: ecoDarkGreen,
      child: Row(
        children: [
          IconButton(
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: const Icon(
              Icons.menu,
              color: Colors.white,
              size: 34,
            ),
          ),
          const Expanded(
            child: Text(
              'Ecostar Maroc',
              style: TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            onPressed: () => openPage(
              context,
              'المزامنة مع Firebase',
            ),
            icon: const Icon(
              Icons.cloud_sync,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  // منطقة الشعار
  Widget _brandSection() {
    return Container(
      height: 315,
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(0, 0, 0, 0),
      color: Colors.white,
      child: Stack(
        children: [
          Positioned(
            top: -90,
            left: -100,
            child: Container(
              width: 300,
              height: 190,
              decoration: BoxDecoration(
                border: Border.all(color: ecoYellow, width: 12),
                borderRadius: BorderRadius.circular(200),
              ),
            ),
          ),
          Positioned(
            top: -75,
            right: -120,
            child: Container(
              width: 300,
              height: 190,
              decoration: BoxDecoration(
                border: Border.all(color: ecoGreen, width: 12),
                borderRadius: BorderRadius.circular(200),
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    height: 190,
                    width: 240,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) {
                      return const Icon(
                        Icons.eco,
                        color: ecoGreen,
                        size: 125,
                      );
                    },
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Gestion et valorisation des résidus',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: ecoGreen,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // شريط الترحيب
  Widget _welcomeBanner() {
    return Container(
      height: 112,
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF079B29), ecoDarkGreen],
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: ecoGreen.withOpacity(0.20),
            blurRadius: 9,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Row(
        children: [
          SizedBox(width: 14),
          Icon(Icons.eco, color: Colors.white, size: 49),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'مرحباً بك في نظام تدبير\nجمع الزيوت المستعملة',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 23,
                fontWeight: FontWeight.bold,
                height: 1.4,
              ),
            ),
          ),
          Icon(
            Icons.recycling,
            color: Colors.white,
            size: 51,
          ),
          SizedBox(width: 14),
        ],
      ),
    );
  }

  // زر حول التطبيق
  Widget _aboutButton(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 285,
        height: 82,
        child: Material(
          color: Colors.white,
          elevation: 3,
          borderRadius: BorderRadius.circular(23),
          child: InkWell(
            borderRadius: BorderRadius.circular(23),
            onTap: () => openPage(context, 'حول التطبيق'),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  backgroundColor: ecoGreen,
                  radius: 25,
                  child: Icon(
                    Icons.info,
                    color: Colors.white,
                    size: 29,
                  ),
                ),
                SizedBox(width: 16),
                Text(
                  'حول التطبيق',
                  style: TextStyle(
                    color: ecoDarkGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 21,
                  ),
                ),
                SizedBox(width: 12),
                Icon(Icons.chevron_right, color: ecoDarkGreen, size: 29),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // أسفل الصفحة
  Widget _footer() {
    return Container(
      height: 125,
      margin: const EdgeInsets.only(top: 15),
      child: CustomPaint(
        painter: FooterPainter(),
        child: const Center(
          child: Padding(
            padding: EdgeInsets.only(top: 43),
            child: Icon(
              Icons.recycling,
              color: ecoGreen,
              size: 56,
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================
// زخرفة أسفل الصفحة
// =====================================

class FooterPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final greenPaint = Paint()..color = ecoGreen;
    final yellowPaint = Paint()..color = ecoYellow;
    final lightPaint = Paint()..color = const Color(0xFFE7F3E5);

    final lightPath = Path()
      ..moveTo(0, 35)
      ..quadraticBezierTo(size.width * .25, 0, size.width * .48, 65)
      ..quadraticBezierTo(size.width * .75, 110, size.width, 25)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(lightPath, lightPaint);

    final yellowPath = Path()
      ..moveTo(0, 75)
      ..quadraticBezierTo(size.width * .3, 35, size.width * .55, 85)
      ..quadraticBezierTo(size.width * .8, 120, size.width, 55)
      ..lineTo(size.width, 95)
      ..quadraticBezierTo(size.width * .7, 150, size.width * .4, 105)
      ..quadraticBezierTo(size.width * .15, 65, 0, 115)
      ..close();

    canvas.drawPath(yellowPath, yellowPaint);

    final greenPath = Path()
      ..moveTo(0, 95)
      ..quadraticBezierTo(size.width * .3, 55, size.width * .55, 105)
      ..quadraticBezierTo(size.width * .8, 145, size.width, 75)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(greenPath, greenPaint);

    final treePaint = Paint()..color = const Color(0xFF36A923);

    canvas.drawCircle(Offset(30, 65), 23, treePaint);
    canvas.drawCircle(Offset(48, 55), 25, treePaint);
    canvas.drawCircle(Offset(65, 69), 19, treePaint);
    canvas.drawRect(
      Rect.fromLTWH(43, 82, 8, 25),
      Paint()..color = const Color(0xFF79552A),
    );

    canvas.drawCircle(
      Offset(size.width - 35, 65),
      23,
      treePaint,
    );
    canvas.drawCircle(
      Offset(size.width - 55, 53),
      24,
      treePaint,
    );
  }

  @override
  bool shouldRepaint(covariant FooterPainter oldDelegate) => false;
}

// =====================================
// بيانات القائمة
// =====================================

class MenuItemData {
  final String title;
  final IconData icon;
  final Color color;

  const MenuItemData(this.title, this.icon, this.color);
}

// =====================================
// بطاقة القائمة الأفقية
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
      elevation: 3,
      shadowColor: ecoDarkGreen.withOpacity(.16),
      borderRadius: BorderRadius.circular(25),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(25),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF073F2B),
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              CircleAvatar(
                radius: 35,
                backgroundColor: color,
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 39,
                ),
              ),
              const SizedBox(width: 3),
              const Icon(
                Icons.chevron_right,
                color: ecoDarkGreen,
                size: 29,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================
// سجل العمليات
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
    if (mounted) setState(() => isLoading = true);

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
        SnackBar(content: Text('تعذر تحميل السجل: $e')),
      );
    }
  }

  Widget historyCard(Map<String, dynamic> item, bool isOutside) {
    final name = item['client_name']?.toString() ?? 'غير محدد';
    final quantity = item['quantity'] ?? 0;
    final date = item['date']?.toString() ?? '';
    final bon = item['bon_number']?.toString() ?? '';

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: ecoGreen.withOpacity(.15),
          child: Icon(
            isOutside ? Icons.event_available : Icons.local_shipping,
            color: ecoGreen,
          ),
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.bold),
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
          backgroundColor: ecoGreen,
          foregroundColor: Colors.white,
          title: const Text('سجل العمليات'),
          actions: [
            IconButton(
              onPressed: loadHistory,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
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
                    ...collections.map((item) => historyCard(item, false)),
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
                    ...outsideVisits.map((item) => historyCard(item, true)),
                  ],
                ),
              ),
      ),
    );
  }
}
