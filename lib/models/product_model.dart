import 'package:kasirku/models/cart_item_model.dart';

class ProductModel {
  new({
    required this.id,
    required this.image,
    required this.name,
    required this.price,
    required this.unit,
  });

  final String id;
  final String image;
  final String name;
  final double price;
  final String unit;

  CartItemModel toCart() {
    return CartItemModel(
      id: id,
      image: image,
      name: name,
      price: price,
      unit: unit,
      qty: 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'image': image,
      'name': name,
      'price': price,
      'unit': unit,
    };
  }

  ProductModel fromMap(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      image: json['image'],
      name: json['name'],
      price: json['price'],
      unit: json['unit'],
    );
  }
}
