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
}
