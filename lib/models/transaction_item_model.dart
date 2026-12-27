import 'package:ulid/ulid.dart';

class TransactionItemModel {
  new({
    String? id,
    required this.transactionId,
    this.productId,
    required this.name,
    required this.price,
    this.discount = 0,
    this.sku = '',
    required this.unit,
    required this.qty,
    double? subtotal,
  }) : id = (id != null && id.isNotEmpty) ? id : Ulid().toBase32(),
       subtotal = subtotal ?? (price * qty);

  final String id;
  final String transactionId;
  final String? productId;
  final String name;
  final double price;
  final double discount;
  final String sku;
  final String unit;
  final double qty;
  final double subtotal;

  TransactionItemModel copyWith({
    String? id,
    String? transactionId,
    String? productId,
    String? name,
    double? price,
    double? discount,
    String? sku,
    String? unit,
    double? qty,
    double? subtotal,
  }) {
    final nextPrice = price ?? this.price;
    final nextQty = qty ?? this.qty;
    return TransactionItemModel(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      price: nextPrice,
      discount: discount ?? this.discount,
      sku: sku ?? this.sku,
      unit: unit ?? this.unit,
      qty: nextQty,
      subtotal: subtotal ?? (nextPrice * nextQty),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'transaction_id': transactionId,
      'product_id': productId,
      'name': name,
      'price': price,
      'discount': discount,
      'sku': sku,
      'unit': unit,
      'qty': qty,
      'subtotal': subtotal,
    };
  }

  factory TransactionItemModel.fromMap(Map<String, dynamic> map) {
    return TransactionItemModel(
      id: map['id']?.toString(),
      transactionId: (map['transaction_id'] as String?) ?? '',
      productId: map['product_id'] as String?,
      name: (map['name'] as String?) ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      discount: (map['discount'] as num?)?.toDouble() ?? 0,
      sku: (map['sku'] as String?) ?? '',
      unit: (map['unit'] as String?) ?? '',
      qty: (map['qty'] as num?)?.toDouble() ?? 0,
      subtotal: (map['subtotal'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => toMap();

  factory TransactionItemModel.fromJson(Map<String, dynamic> json) =>
      TransactionItemModel.fromMap(json);
}
