import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';
import '../models/order_model.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('cafe_ventas.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.execute("DROP TABLE IF EXISTS order_items");
        await db.execute("DROP TABLE IF EXISTS orders");
        await db.execute("DROP TABLE IF EXISTS products");
        await db.execute("DROP TABLE IF EXISTS users");
        await _createDB(db, newVersion);
      },
    );
  }

  Future _createDB(Database db, int version) async {
    // Tabla Usuarios
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        role TEXT NOT NULL
      )
    ''');

    // Tabla Productos
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        package_type TEXT NOT NULL,
        price REAL NOT NULL,
        stock INTEGER NOT NULL,
        image_url TEXT,
        unit TEXT NOT NULL
      )
    ''');

    // Tabla Pedidos
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        client_name TEXT NOT NULL,
        total REAL NOT NULL,
        date TEXT NOT NULL,
        is_notified INTEGER DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    // Detalle del Pedido
    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        product_name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        unit_price REAL NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id)
      )
    ''');

    // Usuario Administrador por defecto
    await db.insert('users', {
      'name': 'Administrador Cafetal',
      'email': 'admin@cafe.com',
      'password': 'admin',
      'role': 'admin'
    });
  }

  // Métodos CRUD Productos
  Future<int> insertProduct(Product product) async {
    final db = await instance.database;
    return await db.insert('products', product.toMap());
  }

  Future<List<Product>> getProducts() async {
    final db = await instance.database;
    final result = await db.query('products');
    return result.map((json) => Product.fromMap(json)).toList();
  }

  // Métodos Autenticación
  Future<int> registerUser(User user) async {
    final db = await instance.database;
    return await db.insert('users', user.toMap());
  }

  Future<User?> login(String email, String password) async {
    final db = await instance.database;
    final maps = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    if (maps.isNotEmpty) return User.fromMap(maps.first);
    return null;
  }

  // Transacción de Compra y Notificaciones
  Future<bool> createOrder(OrderModel order, List<Map<String, dynamic>> items) async {
    final db = await instance.database;
    return await db.transaction((txn) async {
      final orderId = await txn.insert('orders', order.toMap());
      for (var item in items) {
        await txn.insert('order_items', {
          'order_id': orderId,
          'product_id': item['product'].id,
          'product_name': item['product'].name,
          'quantity': item['quantity'],
          'unit_price': item['product'].price,
        });
      }
      return true;
    });
  }

  Future<List<OrderModel>> getUnreadOrders() async {
    final db = await instance.database;
    final result = await db.query('orders', where: 'is_notified = 0', orderBy: 'id DESC');
    return result.map((json) => OrderModel.fromMap(json)).toList();
  }

  Future<void> markOrdersAsRead() async {
    final db = await instance.database;
    await db.update('orders', {'is_notified': 1}, where: 'is_notified = 0');
  }
}