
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
