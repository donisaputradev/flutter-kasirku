import 'package:kasirku/models/product_model.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  static const int _dbVersion = 3;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('flutter_kasirku.db');

    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreateDB,
      onUpgrade: _onUpgradeDB,
    );
  }

  Future<void> _onCreateDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        server_id TEXT,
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

    await db.execute(
      'CREATE INDEX idx_products_name ON products (name)',
    );
    await db.execute(
      'CREATE INDEX idx_products_sku ON products (sku)',
    );
    await db.execute(
      'CREATE INDEX idx_products_deleted_at ON products (deleted_at)',
    );

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        trx_id TEXT NOT NULL,
        total_amount REAL NOT NULL,
        pay_amount REAL NOT NULL,
        change_amount REAL NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _onUpgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE products ADD COLUMN server_id TEXT');
      await db.execute('ALTER TABLE products ADD COLUMN deleted_at TEXT');
      await db.execute(
        'ALTER TABLE products ADD COLUMN is_synced INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute('ALTER TABLE products ADD COLUMN sync_action TEXT');
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_products_name ON products (name)',
      );
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_products_sku ON products (sku)',
      );
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_products_deleted_at ON products (deleted_at)',
      );
    }

    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE products_new (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          server_id TEXT,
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

      await db.execute('''
        INSERT INTO products_new (
          id, server_id, name, image, desc, price, discount, sku, unit, stock,
          created_at, updated_at, deleted_at, is_synced, sync_action
        )
        SELECT
          id, server_id, name, image, desc, price, discount, sku, unit, stock,
          created_at, updated_at, deleted_at, is_synced, sync_action
        FROM products
      ''');

      await db.execute('DROP TABLE products');
      await db.execute('ALTER TABLE products_new RENAME TO products');
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_products_name ON products (name)',
      );
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_products_sku ON products (sku)',
      );
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_products_deleted_at ON products (deleted_at)',
      );
    }
  }

  Future<int> createProduct(ProductModel product) async {
    final db = await database;
    final now = DateTime.now();

    final toInsert = product.copyWith(
      createdAt: now,
      updatedAt: now,
      isSynced: false,
      syncAction: 'create',
    );

    final id = await db.insert('products', toInsert.toMap());

    // Pastikan sku selalu terisi rapi jika belum disediakan
    if (toInsert.sku.isEmpty) {
      final generatedSku = 'SKU-${id.toString().padLeft(4, '0')}';
      await db.update(
        'products',
        {'sku': generatedSku},
        where: 'id = ?',
        whereArgs: [id],
      );
    }

    return id;
  }

  Future<List<ProductModel>> readProducts({
    String query = '',
    int page = 1,
    int limit = 10,
  }) async {
    final db = await database;
    final filter = _buildProductFilter(query);
    final offset = (page - 1) * limit;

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
    final updated = product.copyWith(
      updatedAt: DateTime.now(),
      isSynced: false,
      syncAction: product.serverId != null ? 'update' : 'create',
    );

    return await db.update(
      'products',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;

    final rows = await db.query(
      'products',
      columns: ['id', 'server_id'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (rows.isEmpty) return 0;

    final serverId = rows.first['server_id'] as String?;
    if (serverId != null && serverId.isNotEmpty) {
      // Soft delete agar penghapusan bisa disinkronkan ke server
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

    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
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
  Future<void> markProductSynced(int localId, {String? serverId}) async {
    final db = await database;
    final rows = await db.query(
      'products',
      columns: ['deleted_at'],
      where: 'id = ?',
      whereArgs: [localId],
      limit: 1,
    );
    if (rows.isEmpty) return;

    if (rows.first['deleted_at'] != null) {
      await db.delete('products', where: 'id = ?', whereArgs: [localId]);
      return;
    }

    await db.update(
      'products',
      {
        'server_id': ?serverId,
        'is_synced': 1,
        'sync_action': null,
      },
      where: 'id = ?',
      whereArgs: [localId],
    );
  }

  /// Upsert data produk dari server ke database lokal saat pull sync.
  Future<void> upsertProductsFromServer(List<ProductModel> serverProducts) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final product in serverProducts) {
        final hasServerId =
            product.serverId != null && product.serverId!.isNotEmpty;
        final existing = await txn.query(
          'products',
          columns: ['id'],
          where: hasServerId ? 'server_id = ?' : 'sku = ?',
          whereArgs: [hasServerId ? product.serverId : product.sku],
          limit: 1,
        );

        final syncedProduct = product.copyWith(
          isSynced: true,
          clearSyncAction: true,
        );

        if (existing.isEmpty) {
          if (syncedProduct.deletedAt == null) {
            await txn.insert('products', syncedProduct.toMap());
          }
        } else {
          final localId = (existing.first['id'] as num).toInt();
          if (syncedProduct.deletedAt != null) {
            await txn.delete('products', where: 'id = ?', whereArgs: [localId]);
          } else {
            await txn.update(
              'products',
              syncedProduct.copyWith(id: localId).toMap(),
              where: 'id = ?',
              whereArgs: [localId],
            );
          }
        }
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
