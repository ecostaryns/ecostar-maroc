
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.immersiveSticky,
  );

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

      case 'زيارات خارج التوزيع':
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
              'بياناتك محفوظة محلياً على الهاتف. '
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
        MaterialPageRoute(
          builder: (_) => Directionality(
            textDirection: TextDirection.rtl,
            child: page!,
          ),
        ),
      );
    }
  }

  void showMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        final menuItems = [
          'تسجيل عملية جمع',
          'الزبائن والمحلات',
          'نقط الزيارة',
          'زيارات خارج التوزيع',
          'سجل العمليات',
          'التقارير والإحصائيات',
          'المزامنة مع Firebase',
          'الإعدادات',
          'حول التطبيق',
        ];

        return Directionality(
          textDirection: TextDirection.rtl,
          child: SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: menuItems.map((item) {
                return ListTile(
                  title: Text(item),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    openPage(context, item);
                  },
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  Widget transparentButton({
    required double left,
    required double top,
    required double width,
    required double height,
    required VoidCallback onTap,
  }) {
    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          onTap: onTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SizedBox.expand(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // الصورة الأصلية دون إعادة رسمها
                Image.asset(
                  'assets/images/ecostar_home_design.png',
                  fit: BoxFit.fill,
                  errorBuilder: (_, __, ___) {
                    return const Center(
                      child: Text(
                        'تعذر تحميل صورة الواجهة.\n'
                        'تحقق من assets/images/ecostar_home_design.png',
                        textAlign: TextAlign.center,
                      ),
                    );
                  },
                ),

                // القائمة الجانبية
                transparentButton(
                  left: constraints.maxWidth * .015,
                  top: constraints.maxHeight * .035,
                  width: constraints.maxWidth * .12,
                  height: constraints.maxHeight * .065,
                  onTap: () => showMenu(context),
                ),

                // المزامنة من الشريط العلوي
                transparentButton(
                  left: constraints.maxWidth * .87,
                  top: constraints.maxHeight * .035,
                  width: constraints.maxWidth * .12,
                  height: constraints.maxHeight * .065,
                  onTap: () => openPage(
                    context,
                    'المزامنة مع Firebase',
                  ),
                ),

                // الصف الأول: الزبائن / تسجيل الجمع
                transparentButton(
                  left: constraints.maxWidth * .51,
                  top: constraints.maxHeight * .475,
                  width: constraints.maxWidth * .47,
                  height: constraints.maxHeight * .095,
                  onTap: () => openPage(context, 'الزبائن والمحلات'),
                ),

                transparentButton(
                  left: constraints.maxWidth * .02,
                  top: constraints.maxHeight * .475,
                  width: constraints.maxWidth * .47,
                  height: constraints.maxHeight * .095,
                  onTap: () => openPage(context, 'تسجيل عملية جمع'),
                ),

                // الصف الثاني: الزيارات / نقط الزيارة
                transparentButton(
                  left: constraints.maxWidth * .51,
                  top: constraints.maxHeight * .58,
                  width: constraints.maxWidth * .47,
                  height: constraints.maxHeight * .095,
                  onTap: () => openPage(context, 'زيارات خارج التوزيع'),
                ),

                transparentButton(
                  left: constraints.maxWidth * .02,
                  top: constraints.maxHeight * .58,
                  width: constraints.maxWidth * .47,
                  height: constraints.maxHeight * .095,
                  onTap: () => openPage(context, 'نقط الزيارة'),
                ),

                // الصف الثالث: التقارير / سجل العمليات
                transparentButton(
                  left: constraints.maxWidth * .51,
                  top: constraints.maxHeight * .69,
                  width: constraints.maxWidth * .47,
                  height: constraints.maxHeight * .095,
                  onTap: () => openPage(context, 'التقارير والإحصائيات'),
                ),

                transparentButton(
                  left: constraints.maxWidth * .02,
                  top: constraints.maxHeight * .69,
                  width: constraints.maxWidth * .47,
                  height: constraints.maxHeight * .095,
                  onTap: () => openPage(context, 'سجل العمليات'),
                ),

                // الصف الرابع: الإعدادات / Firebase
                transparentButton(
                  left: constraints.maxWidth * .51,
                  top: constraints.maxHeight * .795,
                  width: constraints.maxWidth * .47,
                  height: constraints.maxHeight * .095,
                  onTap: () => openPage(context, 'الإعدادات'),
                ),

                transparentButton(
                  left: constraints.maxWidth * .02,
                  top: constraints.maxHeight * .795,
                  width: constraints.maxWidth * .47,
                  height: constraints.maxHeight * .095,
                  onTap: () => openPage(context, 'المزامنة مع Firebase'),
                ),

                // حول التطبيق
                transparentButton(
                  left: constraints.maxWidth * .25,
                  top: constraints.maxHeight * .895,
                  width: constraints.maxWidth * .50,
                  height: constraints.maxHeight * .065,
                  onTap: () => openPage(context, 'حول التطبيق'),
                ),
              ],
            ),
          );
        },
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
    return Scaffold(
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
    );
  }
}
