import 'package:kasirku/models/product_model.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:ulid/ulid.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('flutter_kasirku.db');

    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _onCreateDB);
  }

  Future<void> _onCreateDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        image TEXT,
        desc TEXT,
        price REAL NOT NULL,
        discount REAL DEFAULT 0,
        sku TEXT NOT NULL,
        unit TEXT NOT NULL,
        stock REAL NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT,
        is_synced INTEGER NOT NULL DEFAULT 0,
        sync_action TEXT
      )
    ''');

    await db.execute('CREATE INDEX idx_products_name ON products (name)');
    await db.execute('CREATE INDEX idx_products_sku ON products (sku)');
    await db.execute(
      'CREATE INDEX idx_products_deleted_at ON products (deleted_at)',
    );

    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        trx_id TEXT NOT NULL,
        total_amount REAL NOT NULL,
        pay_amount REAL NOT NULL,
        change_amount REAL NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT,
        is_synced INTEGER NOT NULL DEFAULT 0,
        sync_action TEXT
      )
    ''');
  }

  Future<String> createProduct(ProductModel product) async {
    final db = await database;
    final now = DateTime.now();
    final ulid = product.id.isNotEmpty ? product.id : Ulid().toBase32();
    final sku = product.sku.isNotEmpty
        ? product.sku
        : 'SKU-${ulid.substring(ulid.length - 6)}';

    final toInsert = product.copyWith(
      id: ulid,
      sku: sku,
      createdAt: now,
      updatedAt: now,
      isSynced: false,
      syncAction: 'create',
    );

    await db.insert('products', toInsert.toMap());
    return ulid;
  }

  Future<List<ProductModel>> readProducts({
    String query = '',
    int page = 1,
    int limit = 10,
  }) async {
    final db = await database;
    final filter = _buildProductFilter(query);
    final offset = (page - 1) * limit;

    // ULID urut berdasarkan waktu, jadi ORDER BY id DESC = terbaru lebih dulu
    final List<Map<String, dynamic>> items = await db.query(
      'products',
      where: filter.where,
      whereArgs: filter.whereArgs,
      orderBy: 'id DESC',
      limit: limit,
      offset: offset < 0 ? 0 : offset,
    );

    return items.map(ProductModel.fromMap).toList();
  }

  Future<int> countProducts({String query = ''}) async {
    final db = await database;
    final filter = _buildProductFilter(query);

    final result = await db.rawQuery(
      'SELECT COUNT(*) as total FROM products WHERE ${filter.where}',
      filter.whereArgs,
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> updateProduct(ProductModel product) async {
    final db = await database;
    final isPendingCreate = !product.isSynced && product.syncAction == 'create';
    final updated = product.copyWith(
      updatedAt: DateTime.now(),
      isSynced: false,
      syncAction: isPendingCreate ? 'create' : 'update',
    );

    return await db.update(
      'products',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(String id) async {
    final db = await database;

    final rows = await db.query(
      'products',
      columns: ['id', 'is_synced', 'sync_action'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (rows.isEmpty) return 0;

    final isSynced = (rows.first['is_synced'] as num?)?.toInt() == 1;
    final syncAction = rows.first['sync_action'] as String?;

    // Jika data belum pernah dikirim ke server, hapus permanen dari lokal
    if (!isSynced && syncAction == 'create') {
      return await db.delete('products', where: 'id = ?', whereArgs: [id]);
    }

    // Jika sudah ada di server, soft delete agar penghapusan bisa disinkronkan
    final now = DateTime.now().toIso8601String();
    return await db.update(
      'products',
      {
        'deleted_at': now,
        'updated_at': now,
        'is_synced': 0,
        'sync_action': 'delete',
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Ambil produk lokal yang belum tersinkronisasi ke server.
  Future<List<ProductModel>> readUnsyncedProducts() async {
    final db = await database;
    final items = await db.query(
      'products',
      where: 'is_synced = 0',
      orderBy: 'updated_at ASC',
    );
    return items.map(ProductModel.fromMap).toList();
  }

  /// Tandai produk sudah berhasil disinkronkan dengan server.
  Future<void> markProductSynced(String id) async {
    final db = await database;
    final rows = await db.query(
      'products',
      columns: ['deleted_at'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return;

    if (rows.first['deleted_at'] != null) {
      await db.delete('products', where: 'id = ?', whereArgs: [id]);
      return;
    }

    await db.update(
      'products',
      {'is_synced': 1, 'sync_action': null},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Upsert data produk dari server ke database lokal saat pull sync.
  Future<void> upsertProductsFromServer(
    List<ProductModel> serverProducts,
  ) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final product in serverProducts) {
        if (product.deletedAt != null) {
          await txn.delete(
            'products',
            where: 'id = ?',
            whereArgs: [product.id],
          );
          continue;
        }

        final syncedProduct = product.copyWith(
          isSynced: true,
          clearSyncAction: true,
        );

        await txn.insert(
          'products',
          syncedProduct.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  ({String where, List<Object?> whereArgs}) _buildProductFilter(String query) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return (where: 'deleted_at IS NULL', whereArgs: const []);
    }

    final keyword = '%$trimmed%';
    return (
      where: 'deleted_at IS NULL AND (LOWER(name) LIKE ? OR LOWER(sku) LIKE ?)',
      whereArgs: [keyword, keyword],
    );
  }
}
