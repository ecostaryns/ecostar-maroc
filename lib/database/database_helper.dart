
import 'dart:io';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// =========================================
// Database Helper - Ecostar Maroc
// Version 9 - Firebase Sync Ready
// =========================================

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  String get _now => DateTime.now().toUtc().toIso8601String();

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
      version: 9,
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
  // نقاط الزيارة الموزعة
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
  // ترقية قاعدة البيانات إلى الإصدار 9
  // =========================================

  Future<void> _upgradeDB(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    await _createCoreTables(db);
    await _createVisitPointsTable(db);
    await _createOutsideVisitsTable(db);

    // الزبائن
    await _ensureColumn(db, 'clients', 'address', 'TEXT');
    await _ensureColumn(db, 'clients', 'phone', 'TEXT');
    await _ensureColumn(db, 'clients', 'firebase_id', 'TEXT');
    await _ensureColumn(db, 'clients', 'updated_at', 'TEXT');
    await _ensureColumn(
      db, 'clients', 'synced',
      'INTEGER NOT NULL DEFAULT 0',
    );

    // عمليات الجمع
    await _ensureColumn(db, 'collections', 'notes', 'TEXT');
    await _ensureColumn(db, 'collections', 'bon_number', 'TEXT');
    await _ensureColumn(db, 'collections', 'image_path', 'TEXT');
    await _ensureColumn(db, 'collections', 'firebase_id', 'TEXT');
    await _ensureColumn(db, 'collections', 'updated_at', 'TEXT');
    await _ensureColumn(
      db, 'collections', 'synced',
      'INTEGER NOT NULL DEFAULT 0',
    );

    // نقاط الزيارة
    await _ensureColumn(db, 'visit_points', 'city', 'TEXT');
    await _ensureColumn(db, 'visit_points', 'address', 'TEXT');
    await _ensureColumn(
      db, 'visit_points', 'sort_order',
      'INTEGER NOT NULL DEFAULT 0',
    );

    // الزيارات خارج التوزيع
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
  // الزبائن
  // =========================================

  Future<int> addClient(Map<String, dynamic> client) async {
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

  // =========================================
  // حذف عملية الجمع وصورتها
  // =========================================

  Future<int> deleteCollection(int id) async {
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

  // =========================================
  // حذف الصور
  // =========================================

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

  // =========================================
  // حذف الزيارة وصورتها
  // =========================================

  Future<int> deleteOutsideVisit(int id) async {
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
    final db = await database;

    return db.query(
      'clients',
      where: 'synced = ?',
      whereArgs: [0],
    );
  }

  Future<List<Map<String, dynamic>>> getUnsyncedCollections() async {
    final db = await database;

    return db.query(
      'collections',
      where: 'synced = ?',
      whereArgs: [0],
    );
  }

  Future<List<Map<String, dynamic>>> getUnsyncedOutsideVisits() async {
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
