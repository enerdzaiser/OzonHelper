import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/qr_code_model.dart';
import '../models/account_model.dart';
import '../models/fuel_history_model.dart';
import '../models/car_acceptance_model.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._();
  static Future<Database>? _databaseFuture;

  DatabaseService._();

  Future<Database> get database {
    return _databaseFuture ??= _initDatabase();
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'courier_helper.db');
    return await openDatabase(
      path,
      version: 4,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static const String _qrCodesTableSql = '''
    CREATE TABLE IF NOT EXISTS qr_codes (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      code TEXT NOT NULL,
      createdAt TEXT NOT NULL
    )
  ''';

  static const String _accountsTableSql = '''
    CREATE TABLE IF NOT EXISTS accounts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      fullName TEXT NOT NULL,
      phone TEXT NOT NULL,
      type TEXT NOT NULL,
      note TEXT
    )
  ''';

  static const String _fuelHistoryTableSql = '''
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
  ''';

  static const String _carAcceptancesTableSql = '''
    CREATE TABLE IF NOT EXISTS car_acceptances (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      mileage TEXT NOT NULL DEFAULT '',
      fuelLevel TEXT NOT NULL DEFAULT '',
      checks TEXT NOT NULL DEFAULT '{}',
      note TEXT NOT NULL DEFAULT '',
      createdAt TEXT NOT NULL
    )
  ''';

  Future<void> _onCreate(Database db, int version) async {
    await db.execute(_qrCodesTableSql);
    await db.execute(_accountsTableSql);
    await db.execute(_fuelHistoryTableSql);
    await db.execute(_carAcceptancesTableSql);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // v1 → v2: схема qr_codes/accounts менялась.
      // Не удаляем таблицы: создаём недостающие и добавляем недостающие
      // колонки, чтобы сохранить данные пользователя.
      await _ensureTable(
        db,
        table: 'qr_codes',
        createSql: _qrCodesTableSql,
        columns: {
          'name': "TEXT NOT NULL DEFAULT ''",
          'code': "TEXT NOT NULL DEFAULT ''",
          'createdAt': "TEXT NOT NULL DEFAULT ''",
        },
      );
      await _ensureTable(
        db,
        table: 'accounts',
        createSql: _accountsTableSql,
        columns: {
          'fullName': "TEXT NOT NULL DEFAULT ''",
          'phone': "TEXT NOT NULL DEFAULT ''",
          'type': "TEXT NOT NULL DEFAULT ''",
          'note': "TEXT DEFAULT ''",
        },
      );
      await db.rawUpdate(
        "UPDATE qr_codes SET createdAt = ? "
        "WHERE createdAt IS NULL OR createdAt = ''",
        [DateTime.now().toIso8601String()],
      );
    }
    if (oldVersion < 3) {
      // v2 → v3: добавляем таблицу истории расчётов топлива
      await db.execute(_fuelHistoryTableSql);
    }
    if (oldVersion < 4) {
      // v3 → v4: добавляем таблицу истории приёмок автомобиля
      await db.execute(_carAcceptancesTableSql);
    }
  }

  Future<void> _ensureTable(
    Database db, {
    required String table,
    required String createSql,
    required Map<String, String> columns,
  }) async {
    await db.execute(createSql);
    final info = await db.rawQuery('PRAGMA table_info($table)');
    final existingColumns =
        info.map((row) => row['name'] as String? ?? '').toSet();
    for (final entry in columns.entries) {
      if (!existingColumns.contains(entry.key)) {
        await db.execute(
          'ALTER TABLE $table ADD COLUMN ${entry.key} ${entry.value}',
        );
      }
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

  // ---------- Car acceptances ----------
  Future<int> insertCarAcceptance(CarAcceptanceModel item) async {
    final db = await database;
    return await db.insert('car_acceptances', item.toMap());
  }

  Future<List<CarAcceptanceModel>> getCarAcceptances() async {
    final db = await database;
    final maps = await db.query('car_acceptances', orderBy: 'createdAt DESC');
    return maps.map((m) => CarAcceptanceModel.fromMap(m)).toList();
  }

  Future<void> deleteCarAcceptance(int id) async {
    final db = await database;
    await db.delete('car_acceptances', where: 'id = ?', whereArgs: [id]);
  }
}
