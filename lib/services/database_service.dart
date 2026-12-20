import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/qr_code_model.dart';
import '../models/account_model.dart';
import '../models/fuel_history_model.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._();
  static Database? _database;

  DatabaseService._();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'ozon_helper.db');
    return await openDatabase(
      path,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS qr_codes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        code TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS accounts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        fullName TEXT NOT NULL,
        phone TEXT NOT NULL,
        type TEXT NOT NULL,
        note TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS fuel_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        initialMileage REAL NOT NULL,
        finalMileage REAL NOT NULL,
        fuelPresent REAL NOT NULL,
        addLiters REAL NOT NULL,
        consumption REAL NOT NULL,
        refuelings TEXT,
        distance REAL NOT NULL,
        tripLiters REAL NOT NULL,
        available REAL NOT NULL,
        balance REAL NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // v1 → v2: схема qr_codes/accounts сильно менялась
      await db.execute('DROP TABLE IF EXISTS qr_codes');
      await db.execute('DROP TABLE IF EXISTS accounts');
      await db.execute('DROP TABLE IF EXISTS fuel_history');
      await _onCreate(db, newVersion);
      return;
    }
    if (oldVersion < 3) {
      // v2 → v3: добавляем таблицу истории расчётов
      await db.execute('''
        CREATE TABLE IF NOT EXISTS fuel_history (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          initialMileage REAL NOT NULL,
          finalMileage REAL NOT NULL,
          fuelPresent REAL NOT NULL,
          addLiters REAL NOT NULL,
          consumption REAL NOT NULL,
          refuelings TEXT,
          distance REAL NOT NULL,
          tripLiters REAL NOT NULL,
          available REAL NOT NULL,
          balance REAL NOT NULL,
          createdAt TEXT NOT NULL
        )
      ''');
    }
  }

  // ---------- QR codes ----------
  Future<int> insertQrCode(QrCodeModel qr) async {
    final db = await database;
    return await db.insert('qr_codes', qr.toMap());
  }

  Future<List<QrCodeModel>> getQrCodes() async {
    final db = await database;
    final maps = await db.query('qr_codes', orderBy: 'createdAt DESC');
    return maps.map((m) => QrCodeModel.fromMap(m)).toList();
  }

  Future<void> deleteQrCode(int id) async {
    final db = await database;
    await db.delete('qr_codes', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Accounts ----------
  Future<int> insertAccount(AccountModel acc) async {
    final db = await database;
    return await db.insert('accounts', acc.toMap());
  }

  Future<List<AccountModel>> getAccounts() async {
    final db = await database;
    final maps = await db.query('accounts', orderBy: 'fullName ASC');
    return maps.map((m) => AccountModel.fromMap(m)).toList();
  }

  Future<void> deleteAccount(int id) async {
    final db = await database;
    await db.delete('accounts', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Fuel history ----------
  Future<int> insertFuelHistory(FuelHistoryModel h) async {
    final db = await database;
    return await db.insert('fuel_history', h.toMap());
  }

  Future<int> updateFuelHistory(FuelHistoryModel h) async {
    final db = await database;
    return await db.update(
      'fuel_history',
      h.toMap(),
      where: 'id = ?',
      whereArgs: [h.id],
    );
  }

  Future<List<FuelHistoryModel>> getFuelHistory() async {
    final db = await database;
    final maps = await db.query('fuel_history', orderBy: 'createdAt DESC');
    return maps.map((m) => FuelHistoryModel.fromMap(m)).toList();
  }

  Future<void> deleteFuelHistory(int id) async {
    final db = await database;
    await db.delete('fuel_history', where: 'id = ?', whereArgs: [id]);
  }
}