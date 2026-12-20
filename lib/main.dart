
import 'package:flutter/material.dart';

void main() {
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
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: ecoGreen,
          foregroundColor: Colors.white,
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
                        'logo.jpg',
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
                        'مرحباً بك في نظام تدبير جمع الزيوت المستعملة',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: ecoGreen,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'معاً من أجل بيئة أفضل',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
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
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.15,
                  children: const [
                    MenuCard(
                      title: 'تسجيل عملية جمع',
                      icon: Icons.add_circle_outline,
                      color: ecoGreen,
                    ),
                    MenuCard(
                      title: 'الزبائن والمحلات',
                      icon: Icons.storefront,
                      color: ecoYellow,
                    ),
                    MenuCard(
                      title: 'نقط الزيارة',
                      icon: Icons.location_on_outlined,
                      color: ecoYellow,
                    ),
                    MenuCard(
                      title: 'الزيارات خارج التوزيع',
                      icon: Icons.event_available,
                      color: ecoGreen,
                    ),
                    MenuCard(
                      title: 'سجل العمليات',
                      icon: Icons.history,
                      color: ecoGreen,
                    ),
                    MenuCard(
                      title: 'التقارير والإحصائيات',
                      icon: Icons.bar_chart,
                      color: ecoYellow,
                    ),
                  ],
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
                      Icon(Icons.cloud_sync, color: ecoYellow, size: 30),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'نظام تدبير ومتابعة عمليات جمع الزيوت المستعملة',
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

class MenuCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;

  const MenuCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('سيتم تطوير قسم $title')),
          );
        },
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
