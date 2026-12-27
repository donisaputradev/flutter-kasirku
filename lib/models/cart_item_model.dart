import 'package:kasirku/models/transaction_item_model.dart';

class CartItemModel {
  new({
    required this.id,
    required this.image,
    required this.name,
    required this.price,
    required this.unit,
    required this.qty,
    this.sku = '',
    this.discount = 0,
  });

  final String id;
  final String image;
  final String name;
  final double price;
  final String unit;
  final String sku;
  final double discount;
  double qty;

  double get total => price * qty;

  TransactionItemModel toTransactionItem(String transactionId) {
    return TransactionItemModel(
      transactionId: transactionId,
      productId: id,
      name: name,
      price: price,
      discount: discount,
      sku: sku,
      unit: unit,
      qty: qty,
      subtotal: total,
    );
  }
}
