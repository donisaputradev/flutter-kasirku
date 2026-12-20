import 'package:kasirku/models/cart_item_model.dart';

class ProductModel {
  new({
    this.id = 0,
    this.productId = 'PRD-000',
    this.image = '',
    required this.name,
    required this.price,
    required this.unit,
  });

  final int id;
  final String productId;
  final String image;
  final String name;
  final double price;
  final String unit;

  CartItemModel toCart() {
    return CartItemModel(
      id: id,
      productId: productId,
      image: image,
      name: name,
      price: price,
      unit: unit,
      qty: 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != 0) 'id': id,
      'product_id': id != 0 ? 'PRD-00$id' : productId,
      'image': image,
      'name': name,
      'price': price,
      'unit': unit,
    };
  }

  static ProductModel fromMap(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      productId: json['product_id'],
      image: json['image'],
      name: json['name'],
      price: json['price'],
      unit: json['unit'],
    );
  }
}
