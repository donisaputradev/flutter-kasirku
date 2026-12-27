import 'package:flutter/foundation.dart';
import 'package:kasirku/models/transaction_model.dart';
import 'package:kasirku/repositories/transaction_repository.dart';

class TransactionProvider with ChangeNotifier {
  TransactionProvider({
    TransactionRepository? repository,
    this.pageSize = 15,
  }) : _repository = repository ?? LocalTransactionRepository();

  final TransactionRepository _repository;
  final int pageSize;

  final List<TransactionModel> _transactions = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isSubmitting = false;
  bool _hasMore = true;
  bool _hasInitialized = false;
  int _currentPage = 1;
  int _totalItems = 0;
  String _selectedStatus = TransactionStatus.semua;
  String _searchQuery = '';
  String? _errorMessage;

  List<TransactionModel> get transactions => List.unmodifiable(_transactions);
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isSubmitting => _isSubmitting;
  bool get hasMore => _hasMore;
  bool get hasInitialized => _hasInitialized;
  int get currentPage => _currentPage;
  int get totalItems => _totalItems;
  String get selectedStatus => _selectedStatus;
  String get searchQuery => _searchQuery;
  String? get errorMessage => _errorMessage;

  Future<void> loadTransactions({bool refresh = false}) async {
    if (_isLoading && !refresh) return;

    _isLoading = true;
    _errorMessage = null;
    _currentPage = 1;
    notifyListeners();

    try {
      final result = await _repository.fetchTransactions(
        status: _selectedStatus,
        query: _searchQuery,
        page: 1,
        limit: pageSize,
      );

      _transactions
        ..clear()
        ..addAll(result.items);
      _totalItems = result.totalItems;
      _hasMore = result.hasMore;
      _hasInitialized = true;
    } catch (e) {
      _errorMessage = 'Gagal memuat riwayat transaksi: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final result = await _repository.fetchTransactions(
        status: _selectedStatus,
        query: _searchQuery,
        page: nextPage,
        limit: pageSize,
      );

      _transactions.addAll(result.items);
      _currentPage = nextPage;
      _totalItems = result.totalItems;
      _hasMore = result.hasMore;
    } catch (e) {
      _errorMessage = 'Gagal memuat transaksi selanjutnya: $e';
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> setStatus(String status) async {
    if (_selectedStatus == status && _hasInitialized) return;
    _selectedStatus = status;
    await loadTransactions(refresh: true);
  }

  Future<void> search(String query) async {
    final normalized = query.trim();
    if (_searchQuery == normalized && _hasInitialized) return;
    _searchQuery = normalized;
    await loadTransactions(refresh: true);
  }

  Future<void> clearSearch() async {
    if (_searchQuery.isEmpty) return;
    _searchQuery = '';
    await loadTransactions(refresh: true);
  }

  Future<String?> createTransaction(TransactionModel transaction) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final id = await _repository.createTransaction(transaction);
      await loadTransactions(refresh: true);
      return id;
    } catch (e) {
      _errorMessage = 'Gagal menyimpan transaksi: $e';
      notifyListeners();
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> updateStatus(
    String id,
    String status, {
    double? payAmount,
    double? changeAmount,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.updateTransactionStatus(
        id,
        status,
        payAmount: payAmount,
        changeAmount: changeAmount,
      );
      await loadTransactions(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui status transaksi: $e';
      notifyListeners();
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> deleteTransaction(String id) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteTransaction(id);
      await loadTransactions(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus transaksi: $e';
      notifyListeners();
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Helper untuk kebutuhan sinkronisasi dengan server di masa depan.
  Future<List<TransactionModel>> getUnsyncedTransactions() {
    return _repository.getUnsyncedTransactions();
  }

  Future<void> syncFromServer(List<TransactionModel> serverTransactions) async {
    await _repository.syncFromServer(serverTransactions);
    await loadTransactions(refresh: true);
  }
}
