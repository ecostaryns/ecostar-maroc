
import 'package:flutter/material.dart';

import 'auth_service.dart';

const Color ecoGreen = Color(0xFF07852E);
const Color ecoDarkGreen = Color(0xFF075C2C);

class LoginPage extends StatefulWidget {
  final ValueChanged<Map<String, dynamic>> onAuthenticated;

  const LoginPage({
    super.key,
    required this.onAuthenticated,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _loading = true;
  bool _creatingDirector = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _submitting = false;

  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkFirstLaunch();
  }

  Future<void> _checkFirstLaunch() async {
    try {
      final hasUsers = await AuthService.instance.hasUsers();

      if (!mounted) return;

      setState(() {
        _creatingDirector = !hasUsers;
        _loading = false;
        _errorMessage = null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _errorMessage = 'تعذر الاتصال بقاعدة البيانات. أعد تشغيل التطبيق.';
      });
    }
  }

  Future<void> _submit() async {
    if (_submitting || _loading) return;

    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final username = _usernameController.text.trim();
      final password = _passwordController.text;

      if (_creatingDirector) {
        if (password != _confirmController.text) {
          throw StateError('كلمتا المرور غير متطابقتين.');
        }

        await AuthService.instance.createFirstDirector(
          username: username,
          password: password,
        );

        // بعد إنشاء المدير، ننتقل إلى وضع تسجيل الدخول.
        if (mounted) {
          setState(() {
            _creatingDirector = false;
          });
        }
      }

      final user = await AuthService.instance.login(
        username: username,
        password: password,
      );

      if (user == null) {
        throw StateError('اسم المستخدم أو كلمة المرور غير صحيحة.');
      }

      if (!mounted) return;

      widget.onAuthenticated(user);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString()
            .replaceFirst('Bad state: ', '')
            .replaceFirst('Invalid argument(s): ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _submitting = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F7F4),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: ecoGreen,
                        ),
                      )
                    : _buildLoginCard(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginCard() {
    return Card(
      elevation: 5,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/logo.png',
                width: 125,
                height: 125,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) {
                  return const Icon(
                    Icons.eco,
                    size: 85,
                    color: ecoGreen,
                  );
                },
              ),

              const SizedBox(height: 12),

              const Text(
                'ECOSTAR MAROC',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: ecoDarkGreen,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                _creatingDirector
                    ? 'إنشاء حساب المدير'
                    : 'تسجيل الدخول إلى التطبيق',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 28),

              TextFormField(
                controller: _usernameController,
                textDirection: TextDirection.ltr,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'اسم المستخدم',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 3) {
                    return 'أدخل اسم مستخدم من 3 أحرف على الأقل';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _passwordController,
                obscureText: !_showPassword,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: 'كلمة المرور',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _showPassword = !_showPassword;
                      });
                    },
                    icon: Icon(
                      _showPassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'أدخل كلمة المرور';
                  }

                  if (_creatingDirector && value.length < 10) {
                    return 'كلمة المرور يجب أن تكون 10 أحرف على الأقل';
                  }

                  return null;
                },
              ),

              if (_creatingDirector) ...[
                const SizedBox(height: 16),

                TextFormField(
                  controller: _confirmController,
                  obscureText: !_showConfirmPassword,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: 'تأكيد كلمة المرور',
                    prefixIcon: const Icon(Icons.lock_reset),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _showConfirmPassword =
                              !_showConfirmPassword;
                        });
                      },
                      icon: Icon(
                        _showConfirmPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'أعد إدخال كلمة المرور';
                    }

                    if (value != _passwordController.text) {
                      return 'كلمتا المرور غير متطابقتين';
                    }

                    return null;
                  },
                ),
              ],

              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ecoGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          _creatingDirector
                              ? 'إنشاء حساب المدير'
                              : 'تسجيل الدخول',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'تطبيق إدارة جمع الزيوت المستعملة',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black45,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
