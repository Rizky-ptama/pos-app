import 'package:pos_app/domain/entities/transaction_item_entity.dart';

/// Transaction item model for data layer with serialization
class TransactionItemModel extends TransactionItemEntity {
  const TransactionItemModel({
    required super.id,
    required super.transactionId,
    required super.productId,
    required super.productName,
    required super.quantity,
    required super.unitPrice,
    required super.subtotal,
    super.productSku,
    super.discountAmount = 0,
    required super.createdAt,
  });

  /// Create from database map
  factory TransactionItemModel.fromMap(Map<String, dynamic> map) {
    return TransactionItemModel(
      id: map['id'] as String,
      transactionId: map['transaction_id'] as String,
      productId: map['product_id'] as String,
      productName: map['product_name'] as String,
      productSku: map['product_sku'] as String?,
      quantity: map['quantity'] as int,
      unitPrice: (map['unit_price'] as num).toDouble(),
      discountAmount: (map['discount_amount'] as num?)?.toDouble() ?? 0,
      subtotal: (map['subtotal'] as num).toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Create from entity
  factory TransactionItemModel.fromEntity(TransactionItemEntity entity) {
    return TransactionItemModel(
      id: entity.id,
      transactionId: entity.transactionId,
      productId: entity.productId,
      productName: entity.productName,
      productSku: entity.productSku,
      quantity: entity.quantity,
      unitPrice: entity.unitPrice,
      discountAmount: entity.discountAmount,
      subtotal: entity.subtotal,
      createdAt: entity.createdAt,
    );
  }

  /// Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'transaction_id': transactionId,
      'product_id': productId,
      'product_name': productName,
      'product_sku': productSku,
      'quantity': quantity,
      'unit_price': unitPrice,
      'discount_amount': discountAmount,
      'subtotal': subtotal,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Convert to entity
  TransactionItemEntity toEntity() {
    return TransactionItemEntity(
      id: id,
      transactionId: transactionId,
      productId: productId,
      productName: productName,
      productSku: productSku,
      quantity: quantity,
      unitPrice: unitPrice,
      discountAmount: discountAmount,
      subtotal: subtotal,
      createdAt: createdAt,
    );
  }
}
