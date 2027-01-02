import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'clients_page.dart';
import 'collection_page.dart';
import 'visit_points_page.dart';
import 'out_visit_page.dart';
import 'reports_page.dart';
import 'settings_page.dart';
import 'about_page.dart';
import 'users_page.dart';
import 'database/database_helper.dart';
import 'splash_screen.dart';
import 'auth_service.dart';
import 'login_page.dart';

const Color ecoGreen = Color(0xFF07852E);
const Color ecoDarkGreen = Color(0xFF075C2C);

// مفاتيح صلاحيات أقسام التطبيق
class AppPermissions {
  static const String collections = 'collections';
  static const String clients = 'clients';
  static const String visitPoints = 'visit_points';
  static const String outsideVisits = 'outside_visits';
  static const String history = 'history';
  static const String reports = 'reports';
  static const String sync = 'sync';
  static const String settings = 'settings';
  static const String about = 'about';

  static const List<String> all = [
    collections,
    clients,
    visitPoints,
    outsideVisits,
    history,
    reports,
    sync,
    settings,
    about,
  ];
}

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
        child: SplashScreen(
          nextPage: AuthGate(),
        ),
      ),
    );
  }
}

// =====================================
// التحقق من تسجيل الدخول والصلاحيات
// =====================================

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _loading = true;
  Map<String, dynamic>? _currentUser;
  Set<String> _permissions = {};

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  // تحميل صلاحيات المستخدم
  Future<Set<String>> _loadPermissions(
    Map<String, dynamic> user,
  ) async {
    if (user['role'] == 'directeur') {
      return AppPermissions.all.toSet();
    }

    final result = <String>{};

    for (final permission in AppPermissions.all) {
      final allowed =
          await AuthService.instance.hasPermission(permission);

      if (allowed) {
        result.add(permission);
      }
    }

    return result;
  }

  // استعادة الجلسة السابقة
  Future<void> _restoreSession() async {
    try {
      final user = await AuthService.instance.getCurrentUser();

      if (user != null) {
        await DatabaseHelper.instance.setCurrentUser(
          user['id'] as int,
        );

        final permissions = await _loadPermissions(user);

        if (!mounted) return;

        setState(() {
          _currentUser = user;
          _permissions = permissions;
          _loading = false;
        });
      } else {
        await DatabaseHelper.instance.setCurrentUser(null);

        if (!mounted) return;

        setState(() {
          _currentUser = null;
          _permissions = {};
          _loading = false;
        });
      }
    } catch (e) {
      await DatabaseHelper.instance.setCurrentUser(null);

      if (!mounted) return;

      setState(() {
        _currentUser = null;
        _permissions = {};
        _loading = false;
      });
    }
  }

  // تنفيذ الدخول وربط الجلسة
  Future<void> _onAuthenticated(
    Map<String, dynamic> user,
  ) async {
    if (!mounted) return;

    setState(() {
      _loading = true;
    });

    try {
      await DatabaseHelper.instance.setCurrentUser(
        user['id'] as int,
      );

      final permissions = await _loadPermissions(user);

      if (!mounted) return;

      setState(() {
        _currentUser = user;
        _permissions = permissions;
        _loading = false;
      });
    } catch (e) {
      await DatabaseHelper.instance.setCurrentUser(null);

      if (!mounted) return;

      setState(() {
        _currentUser = null;
        _permissions = {};
        _loading = false;
      });
    }
  }

  // تسجيل الخروج ومسح الجلسة
  Future<void> _logout() async {
    await AuthService.instance.logout();

    await DatabaseHelper.instance.setCurrentUser(null);

    if (!mounted) return;

    setState(() {
      _currentUser = null;
      _permissions = {};
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF4F7F4),
        body: Center(
          child: CircularProgressIndicator(
            color: ecoGreen,
          ),
        ),
      );
    }

    if (_currentUser == null) {
      return LoginPage(
        onAuthenticated: _onAuthenticated,
      );
    }

    return HomePage(
      currentUser: _currentUser!,
      permissions: _permissions,
      onLogout: _logout,
    );
  }
}

// =====================================
// الصفحة الرئيسية
// =====================================

class HomePage extends StatelessWidget {
  final Map<String, dynamic> currentUser;
  final Set<String> permissions;
  final VoidCallback onLogout;

  const HomePage({
    super.key,
    required this.currentUser,
    required this.permissions,
    required this.onLogout,
  });

  bool can(String permission) {
    return currentUser['role'] == 'directeur' ||
        permissions.contains(permission);
  }

  String? permissionForTitle(String title) {
    switch (title) {
      case 'تسجيل عملية جمع':
        return AppPermissions.collections;

      case 'الزبائن والمحلات':
        return AppPermissions.clients;

      case 'نقط الزيارة':
        return AppPermissions.visitPoints;

      case 'زيارات خارج التوزيع':
        return AppPermissions.outsideVisits;

      case 'سجل العمليات':
        return AppPermissions.history;

      case 'التقارير والإحصائيات':
        return AppPermissions.reports;

      case 'المزامنة مع Firebase':
        return AppPermissions.sync;

      case 'الإعدادات':
        return AppPermissions.settings;

      case 'حول التطبيق':
        return AppPermissions.about;
    }

    return null;
  }

  // فتح الأقسام
  void openPage(BuildContext context, String title) {

    // إدارة المستخدمين: المدير فقط
    if (title == 'إدارة المستخدمين') {
      if (currentUser['role'] != 'directeur') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('هذه الصفحة متاحة للمدير فقط.'),
          ),
        );
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const Directionality(
            textDirection: TextDirection.rtl,
            child: UsersPage(),
          ),
        ),
      );

      return;
    }

    final requiredPermission = permissionForTitle(title);

    if (requiredPermission == null || !can(requiredPermission)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ليست لديك صلاحية الدخول إلى هذا القسم.'),
        ),
      );
      return;
    }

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
          builder: (dialogContext) => AlertDialog(
            title: const Text('المزامنة مع Firebase'),
            content: const Text(
              'بياناتك محفوظة محلياً على الهاتف. '
              'تأكد من إكمال إعداد Firebase لتفعيل المزامنة السحابية.',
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
        MaterialPageRoute(
          builder: (_) => Directionality(
            textDirection: TextDirection.rtl,
            child: page!,
          ),
        ),
      );
    }
  }

  // القائمة الجانبية
  void showMenu(BuildContext context) {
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

    // إضافة إدارة المستخدمين للمدير فقط
    if (currentUser['role'] == 'directeur') {
      menuItems.add('إدارة المستخدمين');
    }

    final visibleItems = menuItems.where((item) {

      // إدارة المستخدمين تظهر للمدير فقط
      if (item == 'إدارة المستخدمين') {
        return currentUser['role'] == 'directeur';
      }

      final permission = permissionForTitle(item);
      return permission != null && can(permission);
    }).toList();

    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: [
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE5F3E9),
                    child: Icon(
                      Icons.person,
                      color: ecoGreen,
                    ),
                  ),
                  title: Text(
                    currentUser['username']?.toString() ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    currentUser['role'] == 'directeur'
                        ? 'المدير'
                        : 'المسؤول',
                  ),
                ),

                const Divider(),

                ...visibleItems.map((item) {
                  return ListTile(
                    leading: item == 'إدارة المستخدمين'
                        ? const Icon(
                            Icons.manage_accounts,
                            color: ecoGreen,
                          )
                        : null,
                    title: Text(item),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      openPage(context, item);
                    },
                  );
                }),

                const Divider(),

                ListTile(
                  leading: const Icon(
                    Icons.logout,
                    color: Colors.red,
                  ),
                  title: const Text(
                    'تسجيل الخروج',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);

                    showDialog(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('تسجيل الخروج'),
                        content: const Text(
                          'هل تريد تسجيل الخروج من التطبيق؟',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(dialogContext);
                            },
                            child: const Text('إلغاء'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(dialogContext);
                              onLogout();
                            },
                            child: const Text(
                              'خروج',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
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

                // المزامنة
                if (can(AppPermissions.sync))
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

                // الصف الأول
                if (can(AppPermissions.clients))
                  transparentButton(
                    left: constraints.maxWidth * .51,
                    top: constraints.maxHeight * .475,
                    width: constraints.maxWidth * .47,
                    height: constraints.maxHeight * .095,
                    onTap: () => openPage(
                      context,
                      'الزبائن والمحلات',
                    ),
                  ),

                if (can(AppPermissions.collections))
                  transparentButton(
                    left: constraints.maxWidth * .02,
                    top: constraints.maxHeight * .475,
                    width: constraints.maxWidth * .47,
                    height: constraints.maxHeight * .095,
                    onTap: () => openPage(
                      context,
                      'تسجيل عملية جمع',
                    ),
                  ),

                // الصف الثاني
                if (can(AppPermissions.outsideVisits))
                  transparentButton(
                    left: constraints.maxWidth * .51,
                    top: constraints.maxHeight * .58,
                    width: constraints.maxWidth * .47,
                    height: constraints.maxHeight * .095,
                    onTap: () => openPage(
                      context,
                      'زيارات خارج التوزيع',
                    ),
                  ),

                if (can(AppPermissions.visitPoints))
                  transparentButton(
                    left: constraints.maxWidth * .02,
                    top: constraints.maxHeight * .58,
                    width: constraints.maxWidth * .47,
                    height: constraints.maxHeight * .095,
                    onTap: () => openPage(
                      context,
                      'نقط الزيارة',
                    ),
                  ),

                // الصف الثالث
                if (can(AppPermissions.reports))
                  transparentButton(
                    left: constraints.maxWidth * .51,
                    top: constraints.maxHeight * .69,
                    width: constraints.maxWidth * .47,
                    height: constraints.maxHeight * .095,
                    onTap: () => openPage(
                      context,
                      'التقارير والإحصائيات',
                    ),
                  ),

                if (can(AppPermissions.history))
                  transparentButton(
                    left: constraints.maxWidth * .02,
                    top: constraints.maxHeight * .69,
                    width: constraints.maxWidth * .47,
                    height: constraints.maxHeight * .095,
                    onTap: () => openPage(
                      context,
                      'سجل العمليات',
                    ),
                  ),

                // الصف الرابع
                if (can(AppPermissions.settings))
                  transparentButton(
                    left: constraints.maxWidth * .51,
                    top: constraints.maxHeight * .795,
                    width: constraints.maxWidth * .47,
                    height: constraints.maxHeight * .095,
                    onTap: () => openPage(
                      context,
                      'الإعدادات',
                    ),
                  ),

                if (can(AppPermissions.sync))
                  transparentButton(
                    left: constraints.maxWidth * .02,
                    top: constraints.maxHeight * .795,
                    width: constraints.maxWidth * .47,
                    height: constraints.maxHeight * .095,
                    onTap: () => openPage(
                      context,
                      'المزامنة مع Firebase',
                    ),
                  ),

                // حول التطبيق
                if (can(AppPermissions.about))
                  transparentButton(
                    left: constraints.maxWidth * .25,
                    top: constraints.maxHeight * .895,
                    width: constraints.maxWidth * .50,
                    height: constraints.maxHeight * .065,
                    onTap: () => openPage(
                      context,
                      'حول التطبيق',
                    ),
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

  Widget historyCard(
    Map<String, dynamic> item,
    bool isOutside,
  ) {
    final name = item['client_name']?.toString() ?? 'غير محدد';
    final quantity = item['quantity'] ?? 0;
    final date = item['date']?.toString() ?? '';
    final bon = item['bon_number']?.toString() ?? '';

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: ecoGreen.withOpacity(.15),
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
    );
  }
}
