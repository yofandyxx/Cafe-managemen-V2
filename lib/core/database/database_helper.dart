import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'scms_pro.db');
    debugPrint('🗄️ [DB] Database path: $path');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onOpen: (db) {
        debugPrint('🗄️ [DB] Database opened successfully');
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    debugPrint('🗄️ [DB] Creating database tables (version $version)...');

    // Users table
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        username TEXT UNIQUE,
        password TEXT,
        role TEXT
      )
    ''');
    debugPrint('  ✅ Created users table');

    // Categories table
    await db.execute('''
      CREATE TABLE categories(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        color TEXT,
        icon TEXT
      )
    ''');
    debugPrint('  ✅ Created categories table');

    // Products table
    await db.execute('''
      CREATE TABLE products(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        price_buy INTEGER,
        price_sell INTEGER,
        stock INTEGER,
        min_stock INTEGER,
        category_id INTEGER,
        image TEXT,
        barcode TEXT,
        description TEXT,
        FOREIGN KEY(category_id) REFERENCES categories(id)
      )
    ''');
    debugPrint('  ✅ Created products table');

    // Tables cafe
    await db.execute('''
      CREATE TABLE tables_cafe(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        table_number TEXT,
        status TEXT
      )
    ''');
    debugPrint('  ✅ Created tables_cafe table');

    // Transactions
    await db.execute('''
      CREATE TABLE transactions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_number TEXT UNIQUE,
        date TEXT,
        cashier TEXT,
        table_number TEXT,
        subtotal INTEGER,
        discount INTEGER,
        tax INTEGER,
        total INTEGER,
        payment_method TEXT
      )
    ''');
    debugPrint('  ✅ Created transactions table');

    // Transaction items
    await db.execute('''
      CREATE TABLE transaction_items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaction_id INTEGER,
        product_name TEXT,
        qty INTEGER,
        price INTEGER,
        subtotal INTEGER,
        FOREIGN KEY(transaction_id) REFERENCES transactions(id) ON DELETE CASCADE
      )
    ''');
    debugPrint('  ✅ Created transaction_items table');

    // Insert sample data
    await _insertSampleData(db);
  }

  Future<void> _insertSampleData(Database db) async {
    // Cek apakah sudah ada data
    final existingUsers = await db.query('users');
    if (existingUsers.isNotEmpty) {
      debugPrint(
          '🗄️ [DB] Database already has data (${existingUsers.length} users), skipping sample insert');
      return;
    }

    debugPrint('🗄️ [DB] Inserting sample data...');

    // Insert admin user
    await db.insert('users', {
      'name': 'Administrator',
      'username': 'admin',
      'password': 'admin123',
      'role': 'admin',
    });
    debugPrint('  ✅ Inserted admin user');

    await db.insert('users', {
      'name': 'Kasir Utama',
      'username': 'kasir',
      'password': 'kasir123',
      'role': 'kasir',
    });
    debugPrint('  ✅ Inserted kasir user');

    // Insert sample categories
    await db.insert('categories', {
      'name': 'Coffee',
      'color': '#10B981',
      'icon': '☕',
    });
    await db.insert('categories', {
      'name': 'Non Coffee',
      'color': '#3B82F6',
      'icon': '🥤',
    });
    await db.insert('categories', {
      'name': 'Snack',
      'color': '#F59E0B',
      'icon': '🍟',
    });
    await db.insert('categories', {
      'name': 'Dessert',
      'color': '#EC4899',
      'icon': '🍰',
    });
    debugPrint('  ✅ Inserted 4 categories');

    // Insert sample products
    await db.insert('products', {
      'name': 'Cappuccino',
      'price_buy': 10000,
      'price_sell': 18000,
      'stock': 50,
      'min_stock': 10,
      'category_id': 1,
      'image': '',
      'barcode': '111222333',
      'description': 'Cappuccino with rich foam',
    });
    await db.insert('products', {
      'name': 'Latte',
      'price_buy': 10000,
      'price_sell': 18000,
      'stock': 45,
      'min_stock': 10,
      'category_id': 1,
      'image': '',
      'barcode': '444555666',
      'description': 'Smooth latte',
    });
    await db.insert('products', {
      'name': 'Ice Lemon Tea',
      'price_buy': 5000,
      'price_sell': 10000,
      'stock': 30,
      'min_stock': 5,
      'category_id': 2,
      'image': '',
      'barcode': '777888999',
      'description': 'Refreshing ice lemon tea',
    });
    await db.insert('products', {
      'name': 'French Fries',
      'price_buy': 8000,
      'price_sell': 15000,
      'stock': 25,
      'min_stock': 8,
      'category_id': 3,
      'image': '',
      'barcode': '000111222',
      'description': 'Crispy french fries',
    });
    debugPrint('  ✅ Inserted 4 sample products');

    // Insert sample tables
    for (int i = 1; i <= 10; i++) {
      await db.insert('tables_cafe', {
        'table_number': 'Meja $i',
        'status': i <= 3 ? 'used' : 'empty',
      });
    }
    debugPrint('  ✅ Inserted 10 tables');

    debugPrint('🗄️ [DB] Sample data insertion complete!');
  }

  // Generic CRUD methods with debug
  Future<int> insert(String table, Map<String, dynamic> data) async {
    debugPrint('🗄️ [DB] Insert into $table: $data');
    final db = await database;
    return await db.insert(table, data);
  }

  Future<List<Map<String, dynamic>>> query(String table) async {
    debugPrint('🗄️ [DB] Query all from $table');
    final db = await database;
    return await db.query(table);
  }

  Future<List<Map<String, dynamic>>> queryWhere(
    String table,
    String where,
    List<dynamic> args,
  ) async {
    debugPrint('🗄️ [DB] Query $table WHERE $where = $args');
    final db = await database;
    return await db.query(table, where: where, whereArgs: args);
  }

  Future<int> update(String table, Map<String, dynamic> data, int id) async {
    debugPrint('🗄️ [DB] Update $table id=$id: $data');
    final db = await database;
    return await db.update(table, data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> delete(String table, int id) async {
    debugPrint('🗄️ [DB] Delete from $table id=$id');
    final db = await database;
    return await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> execute(String sql, List<dynamic> args) async {
    debugPrint('🗄️ [DB] Execute: $sql with args $args');
    final db = await database;
    await db.rawUpdate(sql, args);
  }
}
