// // sqflite => database yang digunakan untuk penyimpanan local di aplikasi mobile.
// data yg disimpan di sqflite itu bentukannya Map<String, dynamic>
// cuma nyimpen tipe data yg sederhana -> int, String, null

// Proses nya
// data awal : objek -> Map<String, dynamic>
// kesimpen
// ambil data dr sqflite -> Map<String, dynamic> -> object

import 'package:sqflite/sqflite.dart';
import 'package:ticketingapp/data/model/request/order_request_model.dart';
import 'package:ticketingapp/data/model/response/category_response_model.dart';
import 'package:ticketingapp/data/model/response/product_response_model.dart';
import 'package:ticketingapp/presentation/home/bloc/checkout/model/order_model.dart';

class ProductLocalDatasource {
  // kita bikin private class
  // untuk mecegah orang bikin atau manggil diluar file ini
  // dan mencegah untuk bikin objek baru secara terus menerus

  // nah gimana caranya biar kita bisa akses ProductLocalDatasource?
  // ini tuh kaya ngunci kantor pusat, biar ga ada yg bikin kantor pusat sendiri
  ProductLocalDatasource._int();


  // karena kita ga bisa bikin objek secara langsung, jadinya kita pake singleton pattern
  // singleton pattern ini memastikan bahwa hanya ada satu objek ProductLocalDatasource di sluruh aplikasi
  // jadinya kita tidak perlu buat objek bau setiap kali ingin mengakses database
  // kita cukup pakai objek 'instance' yang sudah di buat

  // jadi instance itu ibaratnya kayak nama kantor pusat, jdi nnti kantor cabanf tinggal request aja ke instance klo butuh sesuatu
  // dgn singleton patter, smua data tetep teratur, singkron, dan efisien
  
  static final ProductLocalDatasource instance = ProductLocalDatasource._int();

  final String tableProducts = 'products';
  final String tableOrder = 'orders';
  final String tableOrderItems = 'order_items';
  final String tableCategories = 'category';

  // kenapa pake ? krna kan pas awal aplikasi di run, database kan null
  static Database? _database;

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableProducts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        productId INTEGER,
        category_id INTEGER,
        name TEXT NOT NULL,
        description TEXT,
        price TEXT,
        image TEXT,
        stock INTEGER,
        status INTEGER,
        is_favorite INTEGER,
        created_at TEXT,
        updated_at TEXT,
        criteria TEXT
      );
    ''' );

    await db.execute('''
      CREATE TABLE $tableCategories(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        categoryId INTEGER,
        name TEXT NOT NULL,
        description TEXT,
        image TEXT,
        created_at TEXT,
        updated_at TEXT
      );
    ''' );

    await db.execute('''
      CREATE TABLE $tableOrder(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nominal INTEGER,
        payment_method INTEGER,
        payment_amount INTEGER,
        total_price INTEGER,
        total_item INTEGER,
        cashier_id INTEGER,
        cashier_name TEXT,
        transaction_time TEXT,
        is_sync INTEGER DEFAULT 0
      );
    ''' );

    await db.execute('''
      CREATE TABLE $tableOrderItems(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        id_order INTEGER,
        id_product INTEGER,
        quantity INTEGER,
        price INTEGER,
        FOREIGN KEY (id_order) REFERENCES $tableOrder(id),
        FOREIGN KEY (id_product) REFERENCES $tableProducts(id)
      );
    ''' );
  }

  Future<Database> _initDb() async {
    final path = await getDatabasesPath();
    final databasePath = '$path/ticketing1.db';
    return openDatabase(
      databasePath,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<void> insertAllProduct(List<Product> products) async {
    final db = await instance.database;
    for (var product in products) {
      await db.insert(tableProducts, product.toLocalMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  Future<void> removeAllProducts() async {
    final db = await instance.database;
    await db.delete(tableProducts);
  }

  Future<List<Product>> getAllProducts() async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT 
        p.*, 
        c.id as category_id, 
        c.name as category_name, 
        c.description as category_description,
        c.image as category_image, 
        c.created_at as category_created_at, 
        c.updated_at as category_updated_at
      FROM $tableProducts p
      LEFT JOIN $tableCategories c ON p.category_id = c.id
    ''');

    return List.generate(maps.length, (index) {
      final productMap = maps[index];
      final categoryMap = {
        'id': productMap['category_id'],
        'name': productMap['category_name'],
        'description': productMap['category_description'],
        'image': productMap['category_image'],
        'created_at': productMap['category_created_at'],
        'updated_at': productMap['category_updated_at'],
      };
      return Product.fromLocalMap(productMap).copyWith(
        category: Category.fromMap(categoryMap),
      );
    });
  }

  Future<int> insertOrder(OrderModel order) async {
    final db = await instance.database;
    int id = await db.insert(tableOrder, order.toMapForLocal(), conflictAlgorithm: ConflictAlgorithm.replace);
    
    for(var orderItem in order.orders){
      await db.insert(tableOrderItems, orderItem.toMapForLocal(id), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    return id;
  }

  Future<List<OrderModel>> getAllOrders() async {
    final db = await instance.database;
    final result = await db.query('orders', orderBy: 'id DESC');

    return result.map((e) => OrderModel.fromLocalMap(e)).toList();
  }

  // Ambil data order kalau gagal sync
  Future<List<OrderModel>> getOrderisSyncFalse() async {
    final db = await instance.database;
    final result = await db.query(
      'orders', where: 'is_sync = 0'
    );

    return result.map((e) => OrderModel.fromLocalMap(e)).toList();
  }

  // update data order
  Future<void> updateOrderIsSync(int id) async {
    final db = await instance.database;
    await db.update(
      'orders', 
      {'is_sync': 1},
      where: 'id =?', 
      // fungsinya untuk menghindari sql injection
      // ? dengan nilai yg sudah aman
      whereArgs: [id],
    );
  }

  // Get Order Item berdasarkan id Order
  Future<List<OrderItemModel>> getOrderItemsByIdOrder
  (int idOrder) async {
    final db = await instance.database;
    final result = await db.query(
      'order_items', 
      where: 'id_order = $idOrder',
    );

    return result.map((e) => OrderItemModel.fromMap(e)).toList();
  }

  Future<void> insertAllCategory(List<Category> categories) async {
    final db = await instance.database;
    for (var category in categories) {
      await db.insert(tableCategories, category.toMap(), //map<String, dynamic> 
      conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  Future<void> removeAllCategory() async {
    final db = await instance.database;
    await db.delete(tableCategories);
  }
}


// // sqflite => database yang digunakan untuk penyimpanan local di aplikasi mobile.

// import 'package:sqflite/sqflite.dart';
// import 'package:ticketingapp/data/model/response/product_response_model.dart';

// class ProductLocalDatasource {
//   // kita bikin private class
//   ProductLocalDatasource._int();

//   // singleton
//   static final ProductLocalDatasource instance = ProductLocalDatasource._int();

//   final String tableProducts = 'products';
//   final String tableOrder = 'orders';
//   final String tableOrderItems = 'order_items';
//   final String tableCategories = 'category';

//   // Variable untuk nyimpen objek di database
//   // kenapa pake ? karena kan database itu awalnya bisa null sebelum dibuat
//   static Database? _database;

//   Future<void> _createDB(Database db, int version) async {
//     await db.execute('''
//     CREATE TABLE $tableProducts(
//       id INTEGER PRIMARY KEY AUTOINCREMENT,
//       productId INTEGER,
//       category_id INTEGER,
//       name TEXT NOT NULL,
//       description TEXT,
//       price TEXT,
//       image TEXT,
//       stock INTEGER,
//       status INTEGER,
//       is_favorite INTEGER,
//       created_at TEXT,
//       updated_at TEXT,
//       criteria TEXT
//     );
//   ''');

//     await db.execute('''
//     CREATE TABLE $tableCategories(
//       id INTEGER PRIMARY KEY AUTOINCREMENT,
//       categoryId INTEGER,
//       name TEXT NOT NULL,
//       description TEXT,
//       image TEXT,
//       created_at TEXT,
//       updated_at TEXT
//     );
//   ''');

//     await db.execute('''
//     CREATE TABLE $tableOrder(
//       id INTEGER PRIMARY KEY AUTOINCREMENT,
//       nominal INTEGER,
//       payment_method INTEGER,
//       payment_amount INTEGER,
//       total_price INTEGER,
//       total_item INTEGER,
//       cashier_id INTEGER,
//       cashier_name TEXT,
//       transaction_time TEXT,
//       is_sync INTEGER DEFAULT 0
//     );
//   ''');

//     await db.execute('''
//     CREATE TABLE $tableOrderItems(
//       id INTEGER PRIMARY KEY AUTOINCREMENT,
//       id_order INTEGER,
//       id_product INTEGER,
//       quantity INTEGER,
//       price INTEGER,
//       FOREIGN KEY (id_order) REFERENCES $tableOrder(id),
//       FOREIGN KEY (id_product) REFERENCES $tableProducts(id)
//     );
//   ''');
//   }

//   // _initDb
//   // Inisialisasi database
//   Future<Database> _initDb() async {
//     // untuk mendapatkan lokasi penyimpanan database di perangkat
//     final path = await getDatabasesPath();
//     final databasePath = '$path/ticketing.db';
//     // membuka atau bikin database baru
//     return openDatabase(
//       databasePath,
//       version: 1,
//       onCreate: _createDB,
//     );
//   }

//   // ambil atau get database
//   Future<Database> get database async {
//     // klau  misalnya database udah ada, make yg ada aja,
//     // kalau belum ada ya bikin baru
//     if (_database != null) return _database!;
//     _database = await _initDb();
//     return _database!;
//   }

//   // insert semua data produk
//   Future<void> insertAllProduct(List<Product> products) async {
//     final db = await instance.database;
//     for (var product in products) {
//       await db.insert(tableProducts, product.toLocalMap(),
//           // kalau data sudah ada, diganti dengan data yg baru
//           conflictAlgorithm: ConflictAlgorithm.replace);
//     }
//   }

//   // Remove all products
//   // kalau sync data diapus dl biar ga duplikat
//   Future<void> removeAllProducts() async {
//     final db = await instance.database;
//     await db.delete(tableProducts);
//   }

//   // get data product
//   Future<List<Product>> getAllProducts() async {
//     final db = await instance.database;
//     // bikin query
//     // ini buat ambil data product local di sqflite
//     // kita pake left join karena mau menggabungkan tabel produk dengan tavle category
//     final List<Map<String, dynamic>> maps = await db.rawQuery('''
//   SELECT p.*, c.id as category_id, c.name as category_name, c.description as cateory_description,
//   c.image as category_image, c.created_at as category_created_at, c.updated_at as category_updated_at,
//   FROM $tableProducts p
//   LEFT JOIN $tableCategories c ON p.category_id = c.id
// ''');

//     // jadi fungsi left hoin untuk ambil data produk semuanya, terus digabungkan dengan  category
//     // berdasarkan category_id, jdi kalau produk ga punya category, tetep ambil data produk tp category nya null
//     // kita balikin dia ke bentuk list
//     return List.generate(maps.length, (index) {
//       final productMap = maps[index];
//       final categoryMap = {
//         'id': productMap['category_id'],
//         'name': productMap['category_name'],
//         'description': productMap['category_description'],
//         'image': productMap['category_image'],
//         'created_at': productMap['category_created_at'],
//         'updated_at': productMap['category_updated_at'],
//       };
//       return Product.fromLocalMap(productMap)
//           .copyWith(kategori: Kategori.fromMap(categoryMap));
//     });
//   }
// }
