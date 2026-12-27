import 'package:kasirku/hepers/database_helper.dart';
import 'package:kasirku/models/paginated_result.dart';
import 'package:kasirku/models/transaction_model.dart';

/// Kontrak repository transaksi agar mudah diperluas dengan remote data source / sync server.
abstract class TransactionRepository {
  Future<PaginatedResult<TransactionModel>> fetchTransactions({
    String status = TransactionStatus.semua,
    String query = '',
    int page = 1,
    int limit = 15,
  });

  Future<TransactionModel?> getTransactionById(String id);

  Future<String> createTransaction(TransactionModel transaction);

  Future<int> updateTransactionStatus(
    String id,
    String status, {
    double? payAmount,
    double? changeAmount,
  });

  Future<int> deleteTransaction(String id);

  Future<List<TransactionModel>> getUnsyncedTransactions();

  Future<void> markAsSynced(String id);

  Future<void> syncFromServer(List<TransactionModel> serverTransactions);
}

class LocalTransactionRepository implements TransactionRepository {
  LocalTransactionRepository({DatabaseHelper? databaseHelper})
    : _db = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _db;

  @override
  Future<PaginatedResult<TransactionModel>> fetchTransactions({
    String status = TransactionStatus.semua,
    String query = '',
    int page = 1,
    int limit = 15,
  }) async {
    final results = await Future.wait([
      _db.readTransactions(
        status: status,
        query: query,
        page: page,
        limit: limit,
      ),
      _db.countTransactions(status: status, query: query),
    ]);

    return PaginatedResult<TransactionModel>(
      items: results[0] as List<TransactionModel>,
      page: page,
      limit: limit,
      totalItems: results[1] as int,
    );
  }

  @override
  Future<TransactionModel?> getTransactionById(String id) {
    return _db.readTransactionById(id);
  }

  @override
  Future<String> createTransaction(TransactionModel transaction) {
    return _db.createTransaction(transaction);
  }

  @override
  Future<int> updateTransactionStatus(
    String id,
    String status, {
    double? payAmount,
    double? changeAmount,
  }) {
    return _db.updateTransactionStatus(
      id,
      status,
      payAmount: payAmount,
      changeAmount: changeAmount,
    );
  }

  @override
  Future<int> deleteTransaction(String id) {
    return _db.deleteTransaction(id);
  }

  @override
  Future<List<TransactionModel>> getUnsyncedTransactions() {
    return _db.readUnsyncedTransactions();
  }

  @override
  Future<void> markAsSynced(String id) {
    return _db.markTransactionSynced(id);
  }

  @override
  Future<void> syncFromServer(List<TransactionModel> serverTransactions) {
    return _db.upsertTransactionsFromServer(serverTransactions);
  }
}
