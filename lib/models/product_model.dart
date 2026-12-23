import 'package:kasirku/models/cart_item_model.dart';

class ProductModel {
  new({
    this.id = 0,
    this.productId = '',
    this.serverId,
    this.image = '',
    required this.name,
    this.desc = '',
    required this.price,
    this.discount = 0,
    this.sku = '',
    required this.unit,
    this.stock = 0,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.deletedAt,
    this.isSynced = false,
    this.syncAction,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  final int id;
  final String productId;
  final String? serverId;
  final String image;
  final String name;
  final String desc;
  final double price;
  final double discount;
  final String sku;
  final String unit;
  final double stock;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final bool isSynced;
  final String? syncAction;

  double get finalPrice {
    final value = price - discount;
    return value < 0 ? 0 : value;
  }

  String get displayImage {
    if (image.isNotEmpty) return image;
    return 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}&background=random';
  }

  ProductModel copyWith({
    int? id,
    String? productId,
    String? serverId,
    String? image,
    String? name,
    String? desc,
    double? price,
    double? discount,
    String? sku,
    String? unit,
    double? stock,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool? isSynced,
    String? syncAction,
    bool clearSyncAction = false,
    bool clearDeletedAt = false,
  }) {
    return ProductModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      serverId: serverId ?? this.serverId,
      image: image ?? this.image,
      name: name ?? this.name,
      desc: desc ?? this.desc,
      price: price ?? this.price,
      discount: discount ?? this.discount,
      sku: sku ?? this.sku,
      unit: unit ?? this.unit,
      stock: stock ?? this.stock,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      isSynced: isSynced ?? this.isSynced,
      syncAction: clearSyncAction ? null : (syncAction ?? this.syncAction),
    );
  }

  CartItemModel toCart() {
    return CartItemModel(
      id: id,
      productId: productId,
      image: displayImage,
      name: name,
      price: finalPrice,
      unit: unit,
      qty: 1,
    );
  }

  /// Mapping untuk penyimpanan database lokal (SQLite).
  Map<String, dynamic> toMap() {
    return {
      if (id != 0) 'id': id,
      'product_id': productId,
      'server_id': serverId,
      'name': name,
      'image': image,
      'desc': desc,
      'price': price,
      'discount': discount,
      'sku': sku,
      'unit': unit,
      'stock': stock,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'deleted_at': deletedAt?.toIso8601String(),
      'is_synced': isSynced ? 1 : 0,
      'sync_action': syncAction,
    };
  }

  /// Mapping dari row database lokal (SQLite).
  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: (map['id'] as num?)?.toInt() ?? 0,
      productId: (map['product_id'] as String?) ?? '',
      serverId: map['server_id'] as String?,
      image: (map['image'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      desc: (map['desc'] as String?) ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      discount: (map['discount'] as num?)?.toDouble() ?? 0,
      sku: (map['sku'] as String?) ?? '',
      unit: (map['unit'] as String?) ?? '',
      stock: (map['stock'] as num?)?.toDouble() ?? 0,
      createdAt: _parseDateTime(map['created_at']) ?? DateTime.now(),
      updatedAt: _parseDateTime(map['updated_at']) ?? DateTime.now(),
      deletedAt: _parseDateTime(map['deleted_at']),
      isSynced: (map['is_synced'] as num?)?.toInt() == 1,
      syncAction: map['sync_action'] as String?,
    );
  }

  /// Mapping payload JSON untuk sinkronisasi ke server (REST API).
  Map<String, dynamic> toJson() {
    return {
      if (serverId != null) 'id': serverId,
      'product_id': productId,
      'name': name,
      'image': image,
      'desc': desc,
      'price': price,
      'discount': discount,
      'sku': sku,
      'unit': unit,
      'stock': stock,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      if (deletedAt != null) 'deleted_at': deletedAt!.toIso8601String(),
    };
  }

  /// Mapping response JSON dari server (REST API).
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      serverId: json['id']?.toString() ?? json['server_id']?.toString(),
      productId: (json['product_id'] as String?) ?? '',
      image: (json['image'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      desc: (json['desc'] as String?) ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      sku: (json['sku'] as String?) ?? '',
      unit: (json['unit'] as String?) ?? '',
      stock: (json['stock'] as num?)?.toDouble() ?? 0,
      createdAt: _parseDateTime(json['created_at']) ?? DateTime.now(),
      updatedAt: _parseDateTime(json['updated_at']) ?? DateTime.now(),
      deletedAt: _parseDateTime(json['deleted_at']),
      isSynced: true,
      syncAction: null,
    );
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
