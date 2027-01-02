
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
  // اشتقاق كلمة المرور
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
  // مقارنة آمنة للهاش
  // =====================================

  bool _constantTimeEquals(String first, String second) {
    final a = utf8.encode(first);
    final b = utf8.encode(second);

    if (a.length != b.length) return false;

    var difference = 0;

    for (var i = 0; i < a.length; i++) {
      difference |= a[i] ^ b[i];
    }

    return difference == 0;
  }

  // =====================================
  // هل توجد حسابات؟
  // =====================================

  Future<bool> hasUsers() async {
    return _db.hasAnyUsers();
  }

  // =====================================
  // إنشاء المدير الأول فقط
  // =====================================

  Future<int> createFirstDirector({
    required String username,
    required String password,
  }) async {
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

    if (await _db.hasAnyUsers()) {
      throw StateError(
        'تم إنشاء حساب المدير مسبقاً',
      );
    }

    final salt = _generateSalt();
    final hash = await _hashPassword(password, salt);

    return _db.addUser(
      username: cleanUsername,
      passwordHash: hash,
      passwordSalt: salt,
      role: 'directeur',
    );
  }

  // =====================================
  // إنشاء حساب مسؤول بواسطة المدير
  // =====================================

  Future<int> createResponsible({
    required String username,
    required String password,
  }) async {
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

    // قاعدة البيانات تتحقق من أن المستخدم الحالي مدير نشط
    // وتمنع إنشاء مدير ثانٍ.
    final salt = _generateSalt();
    final hash = await _hashPassword(password, salt);

    return _db.addUser(
      username: cleanUsername,
      passwordHash: hash,
      passwordSalt: salt,
      role: 'responsable',
    );
  }

  // =====================================
  // تغيير كلمة مرور مسؤول بواسطة المدير
  // =====================================

  Future<void> changeUserPassword({
    required int userId,
    required String newPassword,
  }) async {
    if (newPassword.length < 10) {
      throw ArgumentError(
        'كلمة المرور يجب أن تتكون من 10 أحرف على الأقل',
      );
    }

    final salt = _generateSalt();
    final hash = await _hashPassword(newPassword, salt);

    // قاعدة البيانات تتحقق من صلاحية المدير
    await _db.updateUserPassword(
      userId: userId,
      passwordHash: hash,
      passwordSalt: salt,
    );
  }

  // =====================================
  // تسجيل الدخول
  // =====================================

  Future<Map<String, dynamic>?> login({
    required String username,
    required String password,
  }) async {
    final cleanUsername = username.trim();

    if (cleanUsername.isEmpty || password.isEmpty) {
      return null;
    }

    final user = await _db.getUserByUsername(
      cleanUsername,
    );

    if (user == null) {
      return null;
    }

    if (user['is_active'] != 1) {
      throw StateError(
        'هذا الحساب معطل. اتصل بالمدير.',
      );
    }

    final salt = user['password_salt']?.toString();
    final savedHash = user['password_hash']?.toString();

    if (salt == null || savedHash == null) {
      return null;
    }

    final enteredHash = await _hashPassword(
      password,
      salt,
    );

    if (!_constantTimeEquals(savedHash, enteredHash)) {
      return null;
    }

    final userId = user['id'] as int;

    await _storage.write(
      key: _sessionKey,
      value: userId.toString(),
    );

    await _db.setCurrentUser(userId);

    return user;
  }

  // =====================================
  // استرجاع المستخدم الحالي
  // =====================================

  Future<Map<String, dynamic>?> getCurrentUser() async {
    final id = await _storage.read(
      key: _sessionKey,
    );

    if (id == null) {
      await _db.setCurrentUser(null);
      return null;
    }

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

    await _db.setCurrentUser(userId);

    return user;
  }

  // =====================================
  // التحقق من صلاحيات المستخدم
  // =====================================

  Future<bool> hasPermission(String permission) async {
    final user = await getCurrentUser();

    if (user == null) {
      return false;
    }

    if (user['role'] == 'directeur') {
      return true;
    }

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
    try {
      await _storage.delete(
        key: _sessionKey,
      );
    } finally {
      await _db.setCurrentUser(null);
    }
  }
}
