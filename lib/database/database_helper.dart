import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Manages SQLite database initialization and connection lifecycle.
class DatabaseHelper {
  /// Singleton instance of [DatabaseHelper].
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  /// Returns the open [Database] instance, initializing it on first access.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('sports_store.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE store_settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        store_name TEXT NOT NULL,
        corporate_name TEXT NOT NULL,
        cnpj TEXT NOT NULL,
        logo_path TEXT,
        state TEXT,
        city TEXT,
        cep TEXT,
        street TEXT,
        number TEXT,
        latitude REAL,
        longitude REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        brand TEXT NOT NULL,
        barcode TEXT,
        description TEXT,
        price REAL NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE product_images (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER NOT NULL,
        image_path TEXT NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (product_id) REFERENCES products (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE clients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        cnpj TEXT NOT NULL,
        corporate_name TEXT NOT NULL,
        phone TEXT,
        email TEXT,
        state TEXT,
        city TEXT,
        cep TEXT,
        street TEXT,
        number TEXT,
        latitude REAL,
        longitude REAL,
        type TEXT,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE carriers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        corporate_name TEXT NOT NULL,
        cnpj TEXT NOT NULL,
        email TEXT,
        phone TEXT,
        cost_per_km REAL NOT NULL,
        minimum_price REAL NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        identifier TEXT NOT NULL,
        client_id INTEGER NOT NULL,
        carrier_id INTEGER,
        payment_method TEXT NOT NULL,
        installments INTEGER DEFAULT 1,
        total_price REAL NOT NULL,
        delivery_date TEXT,
        distance REAL,
        order_notes TEXT,
        payment_notes TEXT,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (client_id) REFERENCES clients (id),
        FOREIGN KEY (carrier_id) REFERENCES carriers (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        unit_price REAL NOT NULL,
        discount_percentage REAL DEFAULT 0.0,
        total_price REAL NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products (id)
      )
    ''');
  }

  /// Closes the database connection if it is open.
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
    }
  }
}