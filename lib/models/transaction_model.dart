import 'package:kasirku/models/transaction_item_model.dart';
import 'package:ulid/ulid.dart';

class TransactionStatus {
  static const String semua = 'semua';
  static const String menunggu = 'menunggu';
  static const String diproses = 'diproses';
  static const String selesai = 'selesai';
  static const String dibatalkan = 'dibatalkan';

  static const List<String> allTabs = [
    semua,
    menunggu,
    diproses,
    selesai,
    dibatalkan,
  ];
}

class TransactionModel {
  new({
    String? id,
    this.trxId = '',
    this.status = TransactionStatus.selesai,
    this.paymentMethod = 'Tunai',
    this.subtotalAmount = 0,
    this.taxAmount = 0,
    this.discountAmount = 0,
    required this.totalAmount,
    required this.payAmount,
    required this.changeAmount,
    List<TransactionItemModel>? items,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.deletedAt,
    this.isSynced = false,
  }) : id = (id != null && id.isNotEmpty) ? id : Ulid().toBase32(),
       items = items ?? const [],
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String trxId;
  final String status;
  final String paymentMethod;
  final double subtotalAmount;
  final double taxAmount;
  final double discountAmount;
  final double totalAmount;
  final double payAmount;
  final double changeAmount;
  final List<TransactionItemModel> items;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final bool isSynced;

  TransactionModel copyWith({
    String? id,
    String? trxId,
    String? status,
    String? paymentMethod,
    double? subtotalAmount,
    double? taxAmount,
    double? discountAmount,
    double? totalAmount,
    double? payAmount,
    double? changeAmount,
    List<TransactionItemModel>? items,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool? isSynced,
    bool clearDeletedAt = false,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      trxId: trxId ?? this.trxId,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      subtotalAmount: subtotalAmount ?? this.subtotalAmount,
      taxAmount: taxAmount ?? this.taxAmount,
      discountAmount: discountAmount ?? this.discountAmount,
      totalAmount: totalAmount ?? this.totalAmount,
      payAmount: payAmount ?? this.payAmount,
      changeAmount: changeAmount ?? this.changeAmount,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      isSynced: isSynced ?? this.isSynced,
    );
  }

  /// Mapping untuk penyimpanan tabel `transactions` (SQLite).
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'trx_id': trxId,
      'status': status,
      'payment_method': paymentMethod,
      'subtotal_amount': subtotalAmount,
      'tax_amount': taxAmount,
      'discount_amount': discountAmount,
      'total_amount': totalAmount,
      'pay_amount': payAmount,
      'change_amount': changeAmount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'deleted_at': deletedAt?.toIso8601String(),
      'is_synced': isSynced ? 1 : 0,
    };
  }

  /// Mapping dari row tabel `transactions` (SQLite).
  factory TransactionModel.fromMap(
    Map<String, dynamic> map, {
    List<TransactionItemModel>? items,
  }) {
    return TransactionModel(
      id: map['id']?.toString(),
      trxId: (map['trx_id'] as String?) ?? '',
      status: (map['status'] as String?) ?? TransactionStatus.selesai,
      paymentMethod: (map['payment_method'] as String?) ?? 'Tunai',
      subtotalAmount: (map['subtotal_amount'] as num?)?.toDouble() ?? 0,
      taxAmount: (map['tax_amount'] as num?)?.toDouble() ?? 0,
      discountAmount: (map['discount_amount'] as num?)?.toDouble() ?? 0,
      totalAmount: (map['total_amount'] as num?)?.toDouble() ?? 0,
      payAmount: (map['pay_amount'] as num?)?.toDouble() ?? 0,
      changeAmount: (map['change_amount'] as num?)?.toDouble() ?? 0,
      items: items,
      createdAt: _parseDateTime(map['created_at']) ?? DateTime.now(),
      updatedAt: _parseDateTime(map['updated_at']) ?? DateTime.now(),
      deletedAt: _parseDateTime(map['deleted_at']),
      isSynced: (map['is_synced'] as num?)?.toInt() == 1,
    );
  }

  /// Mapping payload JSON untuk sinkronisasi ke server (REST API).
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'trx_id': trxId,
      'status': status,
      'payment_method': paymentMethod,
      'subtotal_amount': subtotalAmount,
      'tax_amount': taxAmount,
      'discount_amount': discountAmount,
      'total_amount': totalAmount,
      'pay_amount': payAmount,
      'change_amount': changeAmount,
      'items': items.map((e) => e.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      if (deletedAt != null) 'deleted_at': deletedAt!.toIso8601String(),
    };
  }

  /// Mapping response JSON dari server (REST API).
  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return TransactionModel(
      id: json['id']?.toString(),
      trxId: (json['trx_id'] as String?) ?? '',
      status: (json['status'] as String?) ?? TransactionStatus.selesai,
      paymentMethod: (json['payment_method'] as String?) ?? 'Tunai',
      subtotalAmount: (json['subtotal_amount'] as num?)?.toDouble() ?? 0,
      taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0,
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0,
      payAmount: (json['pay_amount'] as num?)?.toDouble() ?? 0,
      changeAmount: (json['change_amount'] as num?)?.toDouble() ?? 0,
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(TransactionItemModel.fromJson)
          .toList(),
      createdAt: _parseDateTime(json['created_at']) ?? DateTime.now(),
      updatedAt: _parseDateTime(json['updated_at']) ?? DateTime.now(),
      deletedAt: _parseDateTime(json['deleted_at']),
      isSynced: true,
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
