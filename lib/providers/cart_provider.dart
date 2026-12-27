import 'package:kasirku/models/cart_item_model.dart';
import 'package:kasirku/models/transaction_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ulid/ulid.dart';

class CartProvider with ChangeNotifier {
  final List<CartItemModel> _items = [];
  final int _tax = 11;
  double _discountPercent = 0;

  int get tax => _tax;

  double get discountPercent => _discountPercent;

  List<CartItemModel> get items => List.unmodifiable(_items);

  void addToCart(CartItemModel item) {
    final index = _items.indexWhere((e) => e.id == item.id);
    if (index >= 0) {
      _items[index].qty += item.qty;
    } else {
      _items.add(item);
    }

    notifyListeners();
  }

  void incrementProduct(String id) {
    final index = _items.indexWhere((item) => item.id == id);

    if (index >= 0) {
      _items[index].qty++;
    }

    notifyListeners();
  }

  void removeFromCart(String id) {
    final existingProduct = product(id);

    if (existingProduct != null && existingProduct.qty > 1) {
      existingProduct.qty--;
    } else {
      _items.remove(existingProduct);
    }

    if (_items.isEmpty) {
      _discountPercent = 0;
    }

    notifyListeners();
  }

  void setDiscountPercent(double percent) {
    final clamped = percent.clamp(0, 100).toDouble();
    _discountPercent = clamped;
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _discountPercent = 0;
    notifyListeners();
  }

  CartItemModel? product(String id) {
    return _items.where((item) => item.id == id).firstOrNull;
  }

  double productQty(String id) {
    final existingProduct = product(id);
    return existingProduct?.qty ?? 0;
  }

  double get subtotalPrice {
    double total = 0;
    for (final item in _items) {
      total += item.total;
    }
    return total;
  }

  double get pajak {
    return subtotalPrice * _tax / 100;
  }

  double get discountAmount {
    return subtotalPrice * _discountPercent / 100;
  }

  double get totalPrice {
    final total = subtotalPrice + pajak - discountAmount;
    return total < 0 ? 0 : total;
  }

  double get totalQty {
    double total = 0;
    for (final item in _items) {
      total += item.qty;
    }
    return total;
  }

  /// Membangun objek `TransactionModel` lengkap dengan item keranjang saat ini.
  TransactionModel buildTransaction({
    required double payAmount,
    String status = TransactionStatus.selesai,
    String paymentMethod = 'Tunai',
  }) {
    final transactionId = Ulid().toBase32();
    final change = payAmount > totalPrice ? payAmount - totalPrice : 0.0;

    return TransactionModel(
      id: transactionId,
      status: status,
      paymentMethod: paymentMethod,
      subtotalAmount: subtotalPrice,
      taxAmount: pajak,
      discountAmount: discountAmount,
      totalAmount: totalPrice,
      payAmount: payAmount,
      changeAmount: change,
      items: _items
          .map((item) => item.toTransactionItem(transactionId))
          .toList(),
    );
  }
}
