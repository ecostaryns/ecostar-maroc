
import 'package:flutter/material.dart';

import 'clients_page.dart';
import 'collection_page.dart';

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
    }

    if (page != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => page!,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('قسم $title قيد المراجعة'),
          backgroundColor: ecoGreen,
        ),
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
          elevation: 0,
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
                // بطاقة الشعار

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

                        errorBuilder: (
                          context,
                          error,
                          stackTrace,
                        ) {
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

                // القائمة الرئيسية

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

                      onTap: () {
                        openPage(context, item.title);
                      },
                    );
                  },
                ),

                const SizedBox(height: 18),

                // رسالة الشركة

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

// =========================
// بيانات القائمة
// =========================

class MenuItemData {
  final String title;
  final IconData icon;
  final Color color;

  MenuItemData(
    this.title,
    this.icon,
    this.color,
  );
}

// =========================
// بطاقة القائمة
// =========================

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
              Icon(
                icon,
                size: 39,
                color: color,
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
