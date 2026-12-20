import 'package:flutter/foundation.dart';
import 'package:kasirku/hepers/database_helper.dart';
import 'package:kasirku/models/product_model.dart';

class ProductProvider with ChangeNotifier {
  void createProduct({
    required String name,
    required double price,
    required String unit,
  }) async {
    await DatabaseHelper.instance.createProduct(
      ProductModel(name: name, price: price, unit: unit),
    );

    notifyListeners();
  }
}
