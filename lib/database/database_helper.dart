
import 'dart:io';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// =========================================
// Database Helper - Ecostar Maroc
// Version 8
// =========================================

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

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
      version: 8,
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
        phone TEXT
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
  // ترقية قاعدة البيانات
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

    await _ensureColumn(db, 'collections', 'notes', 'TEXT');
    await _ensureColumn(db, 'collections', 'bon_number', 'TEXT');
    await _ensureColumn(db, 'collections', 'image_path', 'TEXT');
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
