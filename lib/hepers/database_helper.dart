import 'package:kasirku/models/product_model.dart';
import 'package:kasirku/models/transaction_item_model.dart';
import 'package:kasirku/models/transaction_model.dart';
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

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreateDB,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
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
        is_synced INTEGER NOT NULL DEFAULT 0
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
        status TEXT NOT NULL DEFAULT 'selesai',
        payment_method TEXT NOT NULL DEFAULT 'Tunai',
        subtotal_amount REAL NOT NULL DEFAULT 0,
        tax_amount REAL NOT NULL DEFAULT 0,
        discount_amount REAL NOT NULL DEFAULT 0,
        total_amount REAL NOT NULL,
        pay_amount REAL NOT NULL,
        change_amount REAL NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT,
        is_synced INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_transactions_status ON transactions (status)',
    );
    await db.execute(
      'CREATE INDEX idx_transactions_deleted_at ON transactions (deleted_at)',
    );

    await db.execute('''
      CREATE TABLE transaction_items (
        id TEXT PRIMARY KEY,
        transaction_id TEXT NOT NULL,
        product_id TEXT,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        discount REAL DEFAULT 0,
        sku TEXT NOT NULL,
        unit TEXT NOT NULL,
        qty REAL NOT NULL,
        subtotal REAL NOT NULL,
        FOREIGN KEY (transaction_id) REFERENCES transactions (id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_transaction_items_trx ON transaction_items (transaction_id)',
    );
  }

  // ==================== PRODUCTS ====================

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
    final now = DateTime.now().toIso8601String();

    return await db.update(
      'products',
      {'deleted_at': now, 'updated_at': now, 'is_synced': 0},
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
      {'is_synced': 1},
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

        final syncedProduct = product.copyWith(isSynced: true);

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

  // ==================== TRANSACTIONS ====================

  Future<String> createTransaction(TransactionModel transaction) async {
    final db = await database;
    final now = DateTime.now();
    final ulid = transaction.id.isNotEmpty ? transaction.id : Ulid().toBase32();
    final trxId = transaction.trxId.isNotEmpty
        ? transaction.trxId
        : 'TRX-${ulid.substring(ulid.length - 6)}';

    final toInsert = transaction.copyWith(
      id: ulid,
      trxId: trxId,
      createdAt: now,
      updatedAt: now,
      isSynced: false,
    );

    await db.transaction((txn) async {
      await txn.insert('transactions', toInsert.toMap());

      for (final item in toInsert.items) {
        final normalizedItem = item.copyWith(transactionId: ulid);
        await txn.insert('transaction_items', normalizedItem.toMap());

        // Kurangi stok produk saat transaksi selesai
        if (toInsert.status == TransactionStatus.selesai &&
            normalizedItem.productId != null &&
            normalizedItem.productId!.isNotEmpty) {
          await txn.rawUpdate(
            '''
            UPDATE products
            SET stock = MAX(stock - ?, 0),
                updated_at = ?,
                is_synced = 0
            WHERE id = ?
            ''',
            [
              normalizedItem.qty,
              now.toIso8601String(),
              normalizedItem.productId,
            ],
          );
        }
      }
    });

    return ulid;
  }

  Future<List<TransactionModel>> readTransactions({
    String status = TransactionStatus.semua,
    String query = '',
    int page = 1,
    int limit = 15,
  }) async {
    final db = await database;
    final filter = _buildTransactionFilter(status: status, query: query);
    final offset = (page - 1) * limit;

    final rows = await db.query(
      'transactions',
      where: filter.where,
      whereArgs: filter.whereArgs,
      orderBy: 'id DESC',
      limit: limit,
      offset: offset < 0 ? 0 : offset,
    );

    if (rows.isEmpty) return [];

    final trxIds = rows.map((row) => row['id'].toString()).toList();
    final itemsByTrx = await _readTransactionItemsMap(db, trxIds);

    return rows.map((row) {
      final id = row['id'].toString();
      return TransactionModel.fromMap(row, items: itemsByTrx[id] ?? const []);
    }).toList();
  }

  Future<int> countTransactions({
    String status = TransactionStatus.semua,
    String query = '',
  }) async {
    final db = await database;
    final filter = _buildTransactionFilter(status: status, query: query);

    final result = await db.rawQuery(
      'SELECT COUNT(*) as total FROM transactions WHERE ${filter.where}',
      filter.whereArgs,
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<TransactionModel?> readTransactionById(String id) async {
    final db = await database;
    final rows = await db.query(
      'transactions',
      where: 'id = ? AND deleted_at IS NULL',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final itemsByTrx = await _readTransactionItemsMap(db, [id]);
    return TransactionModel.fromMap(
      rows.first,
      items: itemsByTrx[id] ?? const [],
    );
  }

  Future<int> updateTransactionStatus(
    String id,
    String status, {
    double? payAmount,
    double? changeAmount,
  }) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();

    return await db.update(
      'transactions',
      {
        'status': status,
        'pay_amount': ?payAmount,
        'change_amount': ?changeAmount,
        'updated_at': now,
        'is_synced': 0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteTransaction(String id) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();

    return await db.update(
      'transactions',
      {'deleted_at': now, 'updated_at': now, 'is_synced': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Ambil transaksi lokal yang belum tersinkronisasi ke server.
  Future<List<TransactionModel>> readUnsyncedTransactions() async {
    final db = await database;
    final rows = await db.query(
      'transactions',
      where: 'is_synced = 0',
      orderBy: 'updated_at ASC',
    );
    if (rows.isEmpty) return [];

    final trxIds = rows.map((row) => row['id'].toString()).toList();
    final itemsByTrx = await _readTransactionItemsMap(db, trxIds);

    return rows.map((row) {
      final id = row['id'].toString();
      return TransactionModel.fromMap(row, items: itemsByTrx[id] ?? const []);
    }).toList();
  }

  /// Tandai transaksi sudah berhasil disinkronkan dengan server.
  Future<void> markTransactionSynced(String id) async {
    final db = await database;
    final rows = await db.query(
      'transactions',
      columns: ['deleted_at'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return;

    if (rows.first['deleted_at'] != null) {
      await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
      return;
    }

    await db.update(
      'transactions',
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Upsert data transaksi beserta itemnya dari server saat pull sync.
  Future<void> upsertTransactionsFromServer(
    List<TransactionModel> serverTransactions,
  ) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final transaction in serverTransactions) {
        if (transaction.deletedAt != null) {
          await txn.delete(
            'transactions',
            where: 'id = ?',
            whereArgs: [transaction.id],
          );
          continue;
        }

        final synced = transaction.copyWith(isSynced: true);
        await txn.insert(
          'transactions',
          synced.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        await txn.delete(
          'transaction_items',
          where: 'transaction_id = ?',
          whereArgs: [synced.id],
        );

        for (final item in synced.items) {
          await txn.insert(
            'transaction_items',
            item.copyWith(transactionId: synced.id).toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }

  Future<Map<String, List<TransactionItemModel>>> _readTransactionItemsMap(
    Database db,
    List<String> transactionIds,
  ) async {
    if (transactionIds.isEmpty) return {};

    final placeholders = List.filled(transactionIds.length, '?').join(', ');
    final rows = await db.query(
      'transaction_items',
      where: 'transaction_id IN ($placeholders)',
      whereArgs: transactionIds,
    );

    final map = <String, List<TransactionItemModel>>{};
    for (final row in rows) {
      final item = TransactionItemModel.fromMap(row);
      map.putIfAbsent(item.transactionId, () => []).add(item);
    }
    return map;
  }

  ({String where, List<Object?> whereArgs}) _buildTransactionFilter({
    required String status,
    required String query,
  }) {
    final conditions = <String>['deleted_at IS NULL'];
    final args = <Object?>[];

    if (status.isNotEmpty && status != TransactionStatus.semua) {
      conditions.add('status = ?');
      args.add(status);
    }

    final trimmed = query.trim().toLowerCase();
    if (trimmed.isNotEmpty) {
      conditions.add('(LOWER(trx_id) LIKE ? OR LOWER(payment_method) LIKE ?)');
      final keyword = '%$trimmed%';
      args.addAll([keyword, keyword]);
    }

    return (where: conditions.join(' AND '), whereArgs: args);
  }
}
