import 'package:kasirku/models/cart_item_model.dart';
import 'package:material_ui/material_ui.dart';

class CartProvider with ChangeNotifier {
  final List<CartItemModel> _items = [];
  final int _tax = 11;

  int get tax => _tax;

  List<CartItemModel> get items => _items;

  void addToCart(CartItemModel item) {
    _items.add(item);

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

    notifyListeners();
  }

  CartItemModel? product(String id) {
    return _items.where((item) => item.id == id).firstOrNull;
  }

  double productQty(String id) {
    final existingProduct = product(id);

    if (existingProduct != null) {
      return existingProduct.qty;
    } else {
      return 0;
    }
  }

  double get subtotalPrice {
    double total = 0;

    for (var item in _items) {
      total = total + item.total;
    }

    return total;
  }

  double get pajak {
    return subtotalPrice * _tax / 100;
  }

  double get totalPrice {
    final discount = 0;

    return subtotalPrice + pajak - discount;
  }

  double get totalQty {
    double total = 0;

    for (var item in _items) {
      total = total + item.qty;
    }

    return total;
  }
}
