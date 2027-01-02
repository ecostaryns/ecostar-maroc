
import 'dart:io';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// =========================================
// Database Helper - Ecostar Maroc
// Version 10 - Security & Permissions
// =========================================

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  String get _now => DateTime.now().toUtc().toIso8601String();

  int? _currentUserId;

  // =========================================
  // المستخدم الحالي والأمان
  // =========================================

  Future<void> setCurrentUser(int? userId) async {
    _currentUserId = userId;
  }

  Future<bool> hasAnyUsers() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM users',
    );

    return (result.first['total'] as int) > 0;
  }

  Future<void> _requireDirector() async {
    final userId = _currentUserId;

    if (userId == null) {
      throw StateError('يجب تسجيل الدخول أولاً');
    }

    final user = await getUserById(userId);

    if (user == null ||
        user['role'] != 'directeur' ||
        user['is_active'] != 1) {
      throw StateError('هذه العملية متاحة للمدير فقط');
    }
  }

  Future<void> _requirePermission(String permission) async {
    final userId = _currentUserId;

    if (userId == null) {
      throw StateError('يجب تسجيل الدخول أولاً');
    }

    final allowed = await hasPermission(userId, permission);

    if (!allowed) {
      throw StateError('ليست لديك صلاحية تنفيذ هذه العملية');
    }
  }

  // =========================================
  // قاعدة البيانات
  // =========================================

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }

    _database = await _initDB('ecostar.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return openDatabase(
      path,
      version: 10,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // =========================================
  // إنشاء قاعدة البيانات
  // =========================================

  Future<void> _createDB(Database db, int version) async {
    await _createCoreTables(db);
    await _createVisitPointsTable(db);
    await _createOutsideVisitsTable(db);
    await _createSecurityTables(db);
    await _createIndexes(db);
  }

  // =========================================
  // الجداول الأساسية
  // =========================================

  Future<void> _createCoreTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS clients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        address TEXT,
        phone TEXT,
        firebase_id TEXT,
        updated_at TEXT,
        synced INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS collections (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        client_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        quantity REAL NOT NULL,
        notes TEXT,
        bon_number TEXT,
        image_path TEXT,
        firebase_id TEXT,
        updated_at TEXT,
        synced INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (client_id)
          REFERENCES clients(id)
          ON DELETE RESTRICT
      )
    ''');
  }

  // =========================================
  // نقاط الزيارة
  // =========================================

  Future<void> _createVisitPointsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS visit_points (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        client_id INTEGER NOT NULL,
        city TEXT,
        address TEXT,
        sort_order INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (client_id)
          REFERENCES clients(id)
          ON DELETE RESTRICT
      )
    ''');
  }

  // =========================================
  // الزيارات خارج التوزيع
  // =========================================

  Future<void> _createOutsideVisitsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS outside_visits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        client_id INTEGER,
        client_name TEXT NOT NULL,
        city TEXT,
        address TEXT,
        date TEXT NOT NULL,
        quantity REAL NOT NULL DEFAULT 0,
        bon_number TEXT,
        image_path TEXT,
        notes TEXT,
        firebase_id TEXT,
        updated_at TEXT,
        synced INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (client_id)
          REFERENCES clients(id)
          ON DELETE SET NULL
      )
    ''');
  }

  // =========================================
  // جداول الأمن والصلاحيات
  // =========================================

  Future<void> _createSecurityTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        password_salt TEXT NOT NULL,
        role TEXT NOT NULL
          CHECK(role IN ('directeur', 'responsable')),
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS user_permissions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        permission TEXT NOT NULL,
        allowed INTEGER NOT NULL DEFAULT 0,
        UNIQUE(user_id, permission),
        FOREIGN KEY(user_id)
          REFERENCES users(id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_users_username
      ON users(username)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_permissions_user
      ON user_permissions(user_id)
    ''');
  }

  // =========================================
  // التأكد من وجود الأعمدة
  // =========================================

  Future<void> _ensureColumn(
    Database db,
    String table,
    String column,
    String definition,
  ) async {
    final columns = await db.rawQuery(
      'PRAGMA table_info($table)',
    );

    final exists = columns.any(
      (item) => item['name'] == column,
    );

    if (!exists) {
      await db.execute(
        'ALTER TABLE $table ADD COLUMN $column $definition',
      );
    }
  }

  // =========================================
  // ترقية قاعدة البيانات إلى الإصدار 10
  // =========================================

  Future<void> _upgradeDB(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    await _createCoreTables(db);
    await _createVisitPointsTable(db);
    await _createOutsideVisitsTable(db);

    await _ensureColumn(db, 'clients', 'address', 'TEXT');
    await _ensureColumn(db, 'clients', 'phone', 'TEXT');
    await _ensureColumn(db, 'clients', 'firebase_id', 'TEXT');
    await _ensureColumn(db, 'clients', 'updated_at', 'TEXT');
    await _ensureColumn(
      db, 'clients', 'synced',
      'INTEGER NOT NULL DEFAULT 0',
    );

    await _ensureColumn(db, 'collections', 'notes', 'TEXT');
    await _ensureColumn(db, 'collections', 'bon_number', 'TEXT');
    await _ensureColumn(db, 'collections', 'image_path', 'TEXT');
    await _ensureColumn(db, 'collections', 'firebase_id', 'TEXT');
    await _ensureColumn(db, 'collections', 'updated_at', 'TEXT');
    await _ensureColumn(
      db, 'collections', 'synced',
      'INTEGER NOT NULL DEFAULT 0',
    );

    await _ensureColumn(db, 'visit_points', 'city', 'TEXT');
    await _ensureColumn(db, 'visit_points', 'address', 'TEXT');
    await _ensureColumn(
      db, 'visit_points', 'sort_order',
      'INTEGER NOT NULL DEFAULT 0',
    );

    await _ensureColumn(db, 'outside_visits', 'client_id', 'INTEGER');
    await _ensureColumn(
      db, 'outside_visits', 'client_name',
      "TEXT NOT NULL DEFAULT ''",
    );
    await _ensureColumn(db, 'outside_visits', 'city', 'TEXT');
    await _ensureColumn(db, 'outside_visits', 'address', 'TEXT');
    await _ensureColumn(
      db, 'outside_visits', 'date',
      "TEXT NOT NULL DEFAULT ''",
    );
    await _ensureColumn(
      db, 'outside_visits', 'quantity',
      'REAL NOT NULL DEFAULT 0',
    );
    await _ensureColumn(db, 'outside_visits', 'bon_number', 'TEXT');
    await _ensureColumn(db, 'outside_visits', 'image_path', 'TEXT');
    await _ensureColumn(db, 'outside_visits', 'notes', 'TEXT');
    await _ensureColumn(db, 'outside_visits', 'firebase_id', 'TEXT');
    await _ensureColumn(db, 'outside_visits', 'updated_at', 'TEXT');
    await _ensureColumn(
      db, 'outside_visits', 'synced',
      'INTEGER NOT NULL DEFAULT 0',
    );

    await _createSecurityTables(db);
    await _createIndexes(db);
  }

  // =========================================
  // الفهارس
  // =========================================

  Future<void> _createIndexes(Database db) async {
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_clients_name
      ON clients(name)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_clients_synced
      ON clients(synced)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_collections_client
      ON collections(client_id)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_collections_date
      ON collections(date)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_collections_synced
      ON collections(synced)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_visit_points_client
      ON visit_points(client_id)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_visit_points_order
      ON visit_points(sort_order)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_outside_visits_date
      ON outside_visits(date)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_outside_visits_synced
      ON outside_visits(synced)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_outside_visits_client
      ON outside_visits(client_id)
    ''');
  }

  // =========================================
  // المستخدمون
  // =========================================

  Future<int> addUser({
    required String username,
    required String passwordHash,
    required String passwordSalt,
    required String role,
  }) async {
    if (role != 'directeur' && role != 'responsable') {
      throw ArgumentError('نوع المستخدم غير صحيح');
    }

    final db = await database;

    return db.transaction((txn) async {
      final countResult = await txn.rawQuery(
        'SELECT COUNT(*) AS total FROM users',
      );

      final total = countResult.first['total'] as int;

      // إنشاء المدير الأول فقط عند عدم وجود أي حساب.
      if (total == 0) {
        if (role != 'directeur') {
          throw StateError(
            'يجب إنشاء حساب المدير أولاً',
          );
        }
      } else {
        // بعد إنشاء أول حساب، لا يسمح إلا للمدير بإنشاء مسؤول.
        if (role != 'responsable') {
          throw StateError(
            'لا يمكن إنشاء مدير ثانٍ',
          );
        }

        final currentId = _currentUserId;

        if (currentId == null) {
          throw StateError('يجب تسجيل الدخول أولاً');
        }

        final currentUser = await txn.query(
          'users',
          where: 'id = ?',
          whereArgs: [currentId],
          limit: 1,
        );

        if (currentUser.isEmpty ||
            currentUser.first['role'] != 'directeur' ||
            currentUser.first['is_active'] != 1) {
          throw StateError(
            'إنشاء المستخدمين متاح للمدير فقط',
          );
        }
      }

      return txn.insert('users', {
        'username': username.trim(),
        'password_hash': passwordHash,
        'password_salt': passwordSalt,
        'role': role,
        'is_active': 1,
        'created_at': _now,
        'updated_at': _now,
      });
    });
  }

  Future<Map<String, dynamic>?> getUserByUsername(
    String username,
  ) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username.trim()],
      limit: 1,
    );

    return result.isEmpty ? null : result.first;
  }

  Future<Map<String, dynamic>?> getUserById(int id) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    return result.isEmpty ? null : result.first;
  }

  Future<List<Map<String, dynamic>>> getUsers() async {
    await _requireDirector();

    final db = await database;

    return db.query(
      'users',
      orderBy: 'created_at DESC',
    );
  }

  Future<int> updateUserPassword({
    required int userId,
    required String passwordHash,
    required String passwordSalt,
  }) async {
    await _requireDirector();

    final db = await database;

    return db.update(
      'users',
      {
        'password_hash': passwordHash,
        'password_salt': passwordSalt,
        'updated_at': _now,
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<int> setUserActive(
    int userId,
    bool active,
  ) async {
    await _requireDirector();

    final db = await database;
    final user = await getUserById(userId);

    if (user == null) return 0;

    if (user['role'] == 'directeur' && !active) {
      throw StateError(
        'لا يمكن تعطيل حساب المدير الرئيسي',
      );
    }

    if (_currentUserId == userId && !active) {
      throw StateError(
        'لا يمكن تعطيل حسابك أثناء استعماله',
      );
    }

    return db.update(
      'users',
      {
        'is_active': active ? 1 : 0,
        'updated_at': _now,
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<int> deleteUser(int userId) async {
    await _requireDirector();

    if (_currentUserId == userId) {
      throw StateError(
        'لا يمكنك حذف الحساب الذي تستعمله حالياً',
      );
    }

    final db = await database;

    return db.transaction((txn) async {
      final user = await txn.query(
        'users',
        columns: ['role'],
        where: 'id = ?',
        whereArgs: [userId],
        limit: 1,
      );

      if (user.isEmpty) return 0;

      if (user.first['role'] == 'directeur') {
        throw StateError(
          'لا يمكن حذف حساب المدير الرئيسي',
        );
      }

      return txn.delete(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );
    });
  }

  // =========================================
  // صلاحيات المستخدمين
  // =========================================

  Future<List<Map<String, dynamic>>> getUserPermissions(
    int userId,
  ) async {
    await _requireDirector();

    final db = await database;

    return db.query(
      'user_permissions',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'permission ASC',
    );
  }

  Future<bool> hasPermission(
    int userId,
    String permission,
  ) async {
    final db = await database;
    final user = await getUserById(userId);

    if (user == null || user['is_active'] != 1) {
      return false;
    }

    if (user['role'] == 'directeur') {
      return true;
    }

    final result = await db.query(
      'user_permissions',
      columns: ['allowed'],
      where: 'user_id = ? AND permission = ?',
      whereArgs: [userId, permission],
      limit: 1,
    );

    return result.isNotEmpty &&
        result.first['allowed'] == 1;
  }

  Future<void> setUserPermission({
    required int userId,
    required String permission,
    required bool allowed,
  }) async {
    await _requireDirector();

    final db = await database;
    final user = await getUserById(userId);

    if (user == null) {
      throw StateError('المستخدم غير موجود');
    }

    if (user['role'] == 'directeur') {
      throw StateError(
        'لا يمكن تعديل صلاحيات المدير الرئيسي',
      );
    }

    await db.insert(
      'user_permissions',
      {
        'user_id': userId,
        'permission': permission,
        'allowed': allowed ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> setUserPermissions({
    required int userId,
    required Map<String, bool> permissions,
  }) async {
    await _requireDirector();

    final db = await database;
    final user = await getUserById(userId);

    if (user == null) {
      throw StateError('المستخدم غير موجود');
    }

    if (user['role'] == 'directeur') {
      throw StateError(
        'لا يمكن تعديل صلاحيات المدير الرئيسي',
      );
    }

    await db.transaction((txn) async {
      for (final entry in permissions.entries) {
        await txn.insert(
          'user_permissions',
          {
            'user_id': userId,
            'permission': entry.key,
            'allowed': entry.value ? 1 : 0,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  // =========================================
  // الزبائن
  // =========================================

  Future<int> addClient(Map<String, dynamic> client) async {
    await _requirePermission('clients');

    final db = await database;

    final data = <String, dynamic>{
      ...client,
      'firebase_id': null,
      'updated_at': _now,
      'synced': 0,
    };

    return db.insert('clients', data);
  }

  Future<List<Map<String, dynamic>>> getClients() async {
    final db = await database;

    return db.query(
      'clients',
      orderBy: 'name COLLATE NOCASE ASC',
    );
  }

  Future<Map<String, dynamic>?> getClientById(int id) async {
    final db = await database;

    final result = await db.query(
      'clients',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    return result.isEmpty ? null : result.first;
  }

  Future<int> updateClient(
    int id,
    Map<String, dynamic> client,
  ) async {
    await _requirePermission('clients');

    final db = await database;

    final data = <String, dynamic>{
      ...client,
      'updated_at': _now,
      'synced': 0,
    };

    return db.update(
      'clients',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteClient(int id) async {
    await _requirePermission('clients');

    final db = await database;

    return db.transaction((txn) async {
      final collections = await txn.query(
        'collections',
        columns: ['id'],
        where: 'client_id = ?',
        whereArgs: [id],
        limit: 1,
      );

      final points = await txn.query(
        'visit_points',
        columns: ['id'],
        where: 'client_id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (collections.isNotEmpty || points.isNotEmpty) {
        throw StateError(
          'لا يمكن حذف الزبون لأنه مرتبط ببيانات مسجلة',
        );
      }

      return txn.delete(
        'clients',
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  Future<List<Map<String, dynamic>>> searchClients(
    String query,
  ) async {
    final db = await database;
    final value = '%${query.trim()}%';

    return db.query(
      'clients',
      where: 'name LIKE ? OR address LIKE ? OR phone LIKE ?',
      whereArgs: [value, value, value],
      orderBy: 'name COLLATE NOCASE ASC',
    );
  }

  // =========================================
  // نقاط الزيارة
  // =========================================

  Future<void> _checkVisitPointDuplicate(
    Transaction txn,
    int clientId, {
    int? editingPointId,
  }) async {
    final result = await txn.query(
      'visit_points',
      columns: ['id'],
      where: editingPointId == null
          ? 'client_id = ?'
          : 'client_id = ? AND id != ?',
      whereArgs: editingPointId == null
          ? [clientId]
          : [clientId, editingPointId],
      limit: 1,
    );

    if (result.isNotEmpty) {
      throw StateError(
        'هذا الزبون موجود بالفعل في نقاط التوزيع',
      );
    }
  }

  Future<int> addVisitPoint(
    Map<String, dynamic> point,
  ) async {
    await _requirePermission('visit_points');

    final db = await database;

    return db.transaction((txn) async {
      final clientId = (point['client_id'] as num).toInt();

      await _checkVisitPointDuplicate(txn, clientId);

      return txn.insert('visit_points', point);
    });
  }

  Future<List<Map<String, dynamic>>> getVisitPoints() async {
    final db = await database;

    return db.rawQuery('''
      SELECT visit_points.*,
             clients.name AS client_name,
             clients.phone AS client_phone
      FROM visit_points
      INNER JOIN clients ON clients.id = visit_points.client_id
      ORDER BY visit_points.sort_order ASC, visit_points.id ASC
    ''');
  }

  Future<int> updateVisitPoint(
    int id,
    Map<String, dynamic> point,
  ) async {
    await _requirePermission('visit_points');

    final db = await database;

    return db.transaction((txn) async {
      final clientId = (point['client_id'] as num).toInt();

      await _checkVisitPointDuplicate(
        txn,
        clientId,
        editingPointId: id,
      );

      return txn.update(
        'visit_points',
        point,
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  Future<int> deleteVisitPoint(int id) async {
    await _requirePermission('visit_points');

    final db = await database;

    return db.delete(
      'visit_points',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // =========================================
  // عمليات جمع الزيت
  // =========================================

  Future<int> addCollection(
    Map<String, dynamic> collection,
  ) async {
    await _requirePermission('collections');

    final db = await database;

    final data = <String, dynamic>{
      ...collection,
      'firebase_id': null,
      'updated_at': _now,
      'synced': 0,
    };

    return db.insert('collections', data);
  }

  Future<List<Map<String, dynamic>>> getCollections() async {
    final db = await database;

    return db.rawQuery('''
      SELECT
        collections.*,
        clients.name AS client_name,
        clients.address AS client_address,
        clients.phone AS client_phone
      FROM collections
      INNER JOIN clients
        ON clients.id = collections.client_id
      ORDER BY collections.date DESC, collections.id DESC
    ''');
  }

  Future<Map<String, dynamic>?> getCollectionById(int id) async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT
        collections.*,
        clients.name AS client_name,
        clients.address AS client_address,
        clients.phone AS client_phone
      FROM collections
      INNER JOIN clients
        ON clients.id = collections.client_id
      WHERE collections.id = ?
      LIMIT 1
    ''', [id]);

    return result.isEmpty ? null : result.first;
  }

  Future<List<Map<String, dynamic>>> getCollectionsByClient(
    int clientId,
  ) async {
    final db = await database;

    return db.query(
      'collections',
      where: 'client_id = ?',
      whereArgs: [clientId],
      orderBy: 'date DESC',
    );
  }

  Future<int> updateCollection(
    int id,
    Map<String, dynamic> collection,
  ) async {
    await _requirePermission('collections');

    final db = await database;

    final data = <String, dynamic>{
      ...collection,
      'updated_at': _now,
      'synced': 0,
    };

    return db.update(
      'collections',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteCollection(int id) async {
    await _requirePermission('collections');

    final db = await database;

    return db.transaction((txn) async {
      final collection = await txn.query(
        'collections',
        columns: ['image_path'],
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (collection.isEmpty) return 0;

      final result = await txn.delete(
        'collections',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (result > 0) {
        await _deleteImageFile(
          collection.first['image_path'] as String?,
        );
      }

      return result;
    });
  }

  // =========================================
  // الزيارات خارج التوزيع
  // =========================================

  Future<int> addOutsideVisit(
    Map<String, dynamic> visit,
  ) async {
    await _requirePermission('outside_visits');

    final db = await database;

    final data = <String, dynamic>{
      ...visit,
      'firebase_id': null,
      'updated_at': _now,
      'synced': 0,
    };

    return db.insert('outside_visits', data);
  }

  Future<List<Map<String, dynamic>>> getOutsideVisits() async {
    final db = await database;

    return db.query(
      'outside_visits',
      orderBy: 'date DESC, id DESC',
    );
  }

  Future<Map<String, dynamic>?> getOutsideVisitById(
    int id,
  ) async {
    final db = await database;

    final result = await db.query(
      'outside_visits',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    return result.isEmpty ? null : result.first;
  }

  Future<int> updateOutsideVisit(
    int id,
    Map<String, dynamic> visit,
  ) async {
    await _requirePermission('outside_visits');

    final db = await database;

    final data = <String, dynamic>{
      ...visit,
      'updated_at': _now,
      'synced': 0,
    };

    return db.update(
      'outside_visits',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> _deleteImageFile(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) {
      return;
    }

    try {
      final imageFile = File(imagePath);

      if (await imageFile.exists()) {
        await imageFile.delete();
      }
    } catch (_) {
      // لا نلغي حذف السجل بسبب خطأ حذف الصورة.
    }
  }

  Future<int> deleteOutsideVisit(int id) async {
    await _requirePermission('outside_visits');

    final db = await database;

    return db.transaction((txn) async {
      final result = await txn.query(
        'outside_visits',
        columns: ['image_path'],
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (result.isEmpty) return 0;

      final deleted = await txn.delete(
        'outside_visits',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (deleted > 0) {
        await _deleteImageFile(
          result.first['image_path'] as String?,
        );
      }

      return deleted;
    });
  }

  // =========================================
  // بيانات المزامنة - Firebase
  // =========================================

  Future<List<Map<String, dynamic>>> getUnsyncedClients() async {
    await _requirePermission('sync');

    final db = await database;

    return db.query(
      'clients',
      where: 'synced = ?',
      whereArgs: [0],
    );
  }

  Future<List<Map<String, dynamic>>> getUnsyncedCollections() async {
    await _requirePermission('sync');

    final db = await database;

    return db.query(
      'collections',
      where: 'synced = ?',
      whereArgs: [0],
    );
  }

  Future<List<Map<String, dynamic>>> getUnsyncedOutsideVisits() async {
    await _requirePermission('sync');

    final db = await database;

    return db.query(
      'outside_visits',
      where: 'synced = ?',
      whereArgs: [0],
    );
  }

  // =========================================
  // تأكيد نجاح المزامنة
  // =========================================

  Future<int> markClientSynced(
    int id,
    String firebaseId,
  ) async {
    await _requirePermission('sync');

    final db = await database;

    return db.update(
      'clients',
      {
        'firebase_id': firebaseId,
        'synced': 1,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> markCollectionSynced(
    int id,
    String firebaseId,
  ) async {
    await _requirePermission('sync');

    final db = await database;

    return db.update(
      'collections',
      {
        'firebase_id': firebaseId,
        'synced': 1,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> markOutsideVisitSynced(
    int id,
    String firebaseId,
  ) async {
    await _requirePermission('sync');

    final db = await database;

    return db.update(
      'outside_visits',
      {
        'firebase_id': firebaseId,
        'synced': 1,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
