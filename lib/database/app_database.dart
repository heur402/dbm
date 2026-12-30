import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._();
  AppDatabase._();

  Database? _db;
  Future<Database>? _opening;

  Future<Database> get database {
    if (_db != null) return Future.value(_db);
    return _opening ??= _openDatabase();
  }

  Future<Database> _openDatabase() async {
    try {
      final db = await _initDb();
      _db = db;
      return db;
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'dbm.db');
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE customers (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        address TEXT,
        notes TEXT,
        is_archived INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tariff_versions (
        id TEXT PRIMARY KEY,
        version_number INTEGER NOT NULL,
        notes TEXT,
        is_active INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        tariff_version_id TEXT NOT NULL,
        name TEXT NOT NULL,
        unit TEXT NOT NULL,
        price_per_unit INTEGER NOT NULL,
        FOREIGN KEY (tariff_version_id) REFERENCES tariff_versions(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE debt_transactions (
        id TEXT PRIMARY KEY,
        reference TEXT NOT NULL UNIQUE,
        customer_id TEXT NOT NULL,
        tariff_version_id TEXT NOT NULL,
        tariff_version_number INTEGER NOT NULL,
        total_amount INTEGER NOT NULL,
        notes TEXT,
        is_archived INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (customer_id) REFERENCES customers(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE debt_items (
        id TEXT PRIMARY KEY,
        debt_transaction_id TEXT NOT NULL,
        product_id TEXT NOT NULL,
        product_name TEXT NOT NULL,
        product_unit TEXT NOT NULL,
        price_per_unit INTEGER NOT NULL,
        quantity REAL NOT NULL,
        subtotal INTEGER NOT NULL,
        FOREIGN KEY (debt_transaction_id) REFERENCES debt_transactions(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE payments (
        id TEXT PRIMARY KEY,
        reference TEXT NOT NULL UNIQUE,
        customer_id TEXT NOT NULL,
        amount INTEGER NOT NULL,
        method TEXT NOT NULL,
        external_reference TEXT,
        notes TEXT,
        is_archived INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (customer_id) REFERENCES customers(id)
      )
    ''');

    await db.insert('tariff_versions', {
      'id': 'initial-tariff',
      'version_number': 1,
      'notes': 'Initial tariff',
      'is_active': 1,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> close() async {
    final db = _db ?? await _opening;
    await db?.close();
    _db = null;
    _opening = null;
  }
}
