
import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'database/database_helper.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final DatabaseHelper _db = DatabaseHelper.instance;

  final FlutterSecureStorage _storage =
      const FlutterSecureStorage();

  final Pbkdf2 _algorithm = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 120000,
    bits: 256,
  );

  static const String _sessionKey = 'ecostar_user_id';

  // =====================================
  // توليد Salt عشوائي
  // =====================================

  String _generateSalt() {
    final random = Random.secure();

    final bytes = List<int>.generate(
      16,
      (_) => random.nextInt(256),
    );

    return base64Encode(bytes);
  }

  // =====================================
  // تشفير كلمة المرور
  // =====================================

  Future<String> _hashPassword(
    String password,
    String salt,
  ) async {
    final key = await _algorithm.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: base64Decode(salt),
    );

    return base64Encode(await key.extractBytes());
  }

  // =====================================
  // هل يوجد مدير أو مستخدم؟
  // =====================================

  Future<bool> hasUsers() async {
    final users = await _db.getUsers();
    return users.isNotEmpty;
  }

  // =====================================
  // إنشاء المدير الأول
  // لا يسمح بإنشاء مدير ثانٍ
  // =====================================

  Future<int> createFirstDirector({
    required String username,
    required String password,
  }) async {
    final users = await _db.getUsers();

    if (users.isNotEmpty) {
      throw StateError(
        'تم إنشاء حساب المدير مسبقاً',
      );
    }

    final cleanUsername = username.trim();

    if (cleanUsername.length < 3) {
      throw ArgumentError(
        'اسم المستخدم يجب أن يتكون من 3 أحرف على الأقل',
      );
    }

    if (password.length < 10) {
      throw ArgumentError(
        'كلمة المرور يجب أن تتكون من 10 أحرف على الأقل',
      );
    }

    final salt = _generateSalt();

    final hash = await _hashPassword(
      password,
      salt,
    );

    return _db.addUser(
      username: cleanUsername,
      passwordHash: hash,
      passwordSalt: salt,
      role: 'directeur',
    );
  }

  // =====================================
  // تسجيل الدخول
  // =====================================

  Future<Map<String, dynamic>?> login({
    required String username,
    required String password,
  }) async {
    final user = await _db.getUserByUsername(
      username.trim(),
    );

    if (user == null) {
      return null;
    }

    if (user['is_active'] != 1) {
      throw StateError(
        'هذا الحساب معطل. اتصل بالمدير.',
      );
    }

    final salt = user['password_salt'] as String;

    final savedHash = user['password_hash'] as String;

    final enteredHash = await _hashPassword(
      password,
      salt,
    );

    if (savedHash != enteredHash) {
      return null;
    }

    await _storage.write(
      key: _sessionKey,
      value: user['id'].toString(),
    );

    return user;
  }

  // =====================================
  // استرجاع المستخدم الحالي
  // =====================================

  Future<Map<String, dynamic>?> getCurrentUser() async {
    final id = await _storage.read(
      key: _sessionKey,
    );

    if (id == null) return null;

    final userId = int.tryParse(id);

    if (userId == null) {
      await logout();
      return null;
    }

    final user = await _db.getUserById(userId);

    if (user == null || user['is_active'] != 1) {
      await logout();
      return null;
    }

    return user;
  }

  // =====================================
  // التحقق من الصلاحيات
  // =====================================

  Future<bool> hasPermission(String permission) async {
    final user = await getCurrentUser();

    if (user == null) return false;

    final userId = user['id'] as int;

    return _db.hasPermission(
      userId,
      permission,
    );
  }

  // =====================================
  // تسجيل الخروج
  // =====================================

  Future<void> logout() async {
    await _storage.delete(key: _sessionKey);
  }
}
