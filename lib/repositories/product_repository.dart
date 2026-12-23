import 'package:kasirku/hepers/database_helper.dart';
import 'package:kasirku/models/paginated_result.dart';
import 'package:kasirku/models/product_model.dart';

/// Kontrak repository produk agar mudah diperluas dengan remote data source / sync server.
abstract class ProductRepository {
  Future<PaginatedResult<ProductModel>> fetchProducts({
    String query = '',
    int page = 1,
    int limit = 10,
  });

  Future<int> createProduct(ProductModel product);

  Future<int> updateProduct(ProductModel product);

  Future<int> deleteProduct(int id);

  Future<List<ProductModel>> getUnsyncedProducts();

  Future<void> markAsSynced(int localId, {String? serverId});

  Future<void> syncFromServer(List<ProductModel> serverProducts);
}

class LocalProductRepository implements ProductRepository {
  LocalProductRepository({DatabaseHelper? databaseHelper})
    : _db = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _db;

  @override
  Future<PaginatedResult<ProductModel>> fetchProducts({
    String query = '',
    int page = 1,
    int limit = 10,
  }) async {
    final results = await Future.wait([
      _db.readProducts(query: query, page: page, limit: limit),
      _db.countProducts(query: query),
    ]);

    return PaginatedResult<ProductModel>(
      items: results[0] as List<ProductModel>,
      page: page,
      limit: limit,
      totalItems: results[1] as int,
    );
  }

  @override
  Future<int> createProduct(ProductModel product) {
    return _db.createProduct(product);
  }

  @override
  Future<int> updateProduct(ProductModel product) {
    return _db.updateProduct(product);
  }

  @override
  Future<int> deleteProduct(int id) {
    return _db.deleteProduct(id);
  }

  @override
  Future<List<ProductModel>> getUnsyncedProducts() {
    return _db.readUnsyncedProducts();
  }

  @override
  Future<void> markAsSynced(int localId, {String? serverId}) {
    return _db.markProductSynced(localId, serverId: serverId);
  }

  @override
  Future<void> syncFromServer(List<ProductModel> serverProducts) {
    return _db.upsertProductsFromServer(serverProducts);
  }
}
