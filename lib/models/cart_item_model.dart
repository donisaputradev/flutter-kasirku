class CartItemModel {
  new({
    required this.id,
    required this.productId,
    required this.image,
    required this.name,
    required this.price,
    required this.unit,
    required this.qty,
  });

  final int id;
  final String productId;
  final String image;
  final String name;
  final double price;
  final String unit;
  double qty;

  double get total => price * qty;
}
