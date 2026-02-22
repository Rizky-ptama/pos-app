import 'package:pos_app/data/models/transaction_item_model.dart';
import 'package:pos_app/domain/entities/transaction_entity.dart';
import 'package:pos_app/domain/entities/transaction_item_entity.dart';

/// Transaction model for data layer with serialization
class TransactionModel extends TransactionEntity {
  const TransactionModel({
    required super.id,
    required super.transactionNumber,
    required super.transactionDate,
    required super.totalAmount,
    required super.paymentMethod,
    required super.paymentStatus,
    required super.createdAt,
    required super.updatedAt,
    super.subtotal = 0,
    super.discountAmount = 0,
    super.discountPercent = 0,
    super.taxAmount = 0,
    super.taxPercent = 0,
    super.customerName,
    super.customerPhone,
    super.notes,
    super.createdBy,
    super.items = const [],
  });

  /// Create from database map
  factory TransactionModel.fromMap(
    Map<String, dynamic> map, {
    List<TransactionItemEntity> items = const [],
  }) {
    return TransactionModel(
      id: map['id'] as String,
      transactionNumber: map['transaction_number'] as String,
      transactionDate: DateTime.parse(map['transaction_date'] as String),
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0,
      discountAmount: (map['discount_amount'] as num?)?.toDouble() ?? 0,
      discountPercent: (map['discount_percent'] as num?)?.toDouble() ?? 0,
      taxAmount: (map['tax_amount'] as num?)?.toDouble() ?? 0,
      taxPercent: (map['tax_percent'] as num?)?.toDouble() ?? 0,
      totalAmount: (map['total_amount'] as num).toDouble(),
      paymentMethod: PaymentMethod.fromString(map['payment_method'] as String),
      paymentStatus: PaymentStatus.fromString(map['payment_status'] as String),
      customerName: map['customer_name'] as String?,
      customerPhone: map['customer_phone'] as String?,
      notes: map['notes'] as String?,
      createdBy: map['created_by'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      items: items,
    );
  }

  /// Create from entity
  factory TransactionModel.fromEntity(TransactionEntity entity) {
    return TransactionModel(
      id: entity.id,
      transactionNumber: entity.transactionNumber,
      transactionDate: entity.transactionDate,
      subtotal: entity.subtotal,
      discountAmount: entity.discountAmount,
      discountPercent: entity.discountPercent,
      taxAmount: entity.taxAmount,
      taxPercent: entity.taxPercent,
      totalAmount: entity.totalAmount,
      paymentMethod: entity.paymentMethod,
      paymentStatus: entity.paymentStatus,
      customerName: entity.customerName,
      customerPhone: entity.customerPhone,
      notes: entity.notes,
      createdBy: entity.createdBy,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      items: entity.items,
    );
  }

  /// Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'transaction_number': transactionNumber,
      'transaction_date': transactionDate.toIso8601String(),
      'subtotal': subtotal,
      'discount_amount': discountAmount,
      'discount_percent': discountPercent,
      'tax_amount': taxAmount,
      'tax_percent': taxPercent,
      'total_amount': totalAmount,
      'payment_method': paymentMethod.name,
      'payment_status': paymentStatus.name,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'notes': notes,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Convert to entity
  TransactionEntity toEntity() {
    return TransactionEntity(
      id: id,
      transactionNumber: transactionNumber,
      transactionDate: transactionDate,
      subtotal: subtotal,
      discountAmount: discountAmount,
      discountPercent: discountPercent,
      taxAmount: taxAmount,
      taxPercent: taxPercent,
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus,
      customerName: customerName,
      customerPhone: customerPhone,
      notes: notes,
      createdBy: createdBy,
      createdAt: createdAt,
      updatedAt: updatedAt,
      items: items,
    );
  }

  /// Get item models
  List<TransactionItemModel> get itemModels {
    return items.map((e) => TransactionItemModel.fromEntity(e)).toList();
  }
}
