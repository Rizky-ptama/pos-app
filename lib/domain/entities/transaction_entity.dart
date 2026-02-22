import 'package:pos_app/domain/entities/transaction_item_entity.dart';

/// Payment method enum
enum PaymentMethod {
  cash,
  transfer,
  qris,
  other;

  String get displayName {
    switch (this) {
      case PaymentMethod.cash:
        return 'Tunai';
      case PaymentMethod.transfer:
        return 'Transfer';
      case PaymentMethod.qris:
        return 'QRIS';
      case PaymentMethod.other:
        return 'Lainnya';
    }
  }

  static PaymentMethod fromString(String value) {
    switch (value.toLowerCase()) {
      case 'cash':
        return PaymentMethod.cash;
      case 'transfer':
        return PaymentMethod.transfer;
      case 'qris':
        return PaymentMethod.qris;
      default:
        return PaymentMethod.other;
    }
  }
}

/// Payment status enum
enum PaymentStatus {
  completed,
  pending,
  cancelled;

  String get displayName {
    switch (this) {
      case PaymentStatus.completed:
        return 'Selesai';
      case PaymentStatus.pending:
        return 'Pending';
      case PaymentStatus.cancelled:
        return 'Dibatalkan';
    }
  }

  static PaymentStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'completed':
        return PaymentStatus.completed;
      case 'pending':
        return PaymentStatus.pending;
      case 'cancelled':
        return PaymentStatus.cancelled;
      default:
        return PaymentStatus.pending;
    }
  }
}

/// Transaction entity representing a complete transaction
class TransactionEntity {
  const TransactionEntity({
    required this.id,
    required this.transactionNumber,
    required this.transactionDate,
    required this.totalAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.createdAt,
    required this.updatedAt,
    this.subtotal = 0,
    this.discountAmount = 0,
    this.discountPercent = 0,
    this.taxAmount = 0,
    this.taxPercent = 0,
    this.customerName,
    this.customerPhone,
    this.notes,
    this.createdBy,
    this.items = const [],
  });

  final String id;
  final String transactionNumber;
  final DateTime transactionDate;
  final double subtotal;
  final double discountAmount;
  final double discountPercent;
  final double taxAmount;
  final double taxPercent;
  final double totalAmount;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final String? customerName;
  final String? customerPhone;
  final String? notes;
  final String? createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<TransactionItemEntity> items;

  /// Get total items count
  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  /// Get formatted total amount
  String get formattedTotalAmount => 'Rp ${_formatNumber(totalAmount.toInt())}';

  /// Get formatted subtotal
  String get formattedSubtotal => 'Rp ${_formatNumber(subtotal.toInt())}';

  /// Get formatted total (alias for formattedTotalAmount)
  String get formattedTotal => formattedTotalAmount;

  /// Get formatted discount amount
  String get formattedDiscountAmount => 'Rp ${_formatNumber(discountAmount.toInt())}';

  /// Get formatted tax amount
  String get formattedTaxAmount => 'Rp ${_formatNumber(taxAmount.toInt())}';

  /// Get payment method label
  String get paymentMethodLabel => paymentMethod.displayName;

  /// Get payment status label
  String get paymentStatusLabel => paymentStatus.displayName;

  /// Get formatted date
  String get formattedDate {
    final day = transactionDate.day.toString().padLeft(2, '0');
    final month = transactionDate.month.toString().padLeft(2, '0');
    final year = transactionDate.year;
    final hour = transactionDate.hour.toString().padLeft(2, '0');
    final minute = transactionDate.minute.toString().padLeft(2, '0');
    return '$day/$month/$year $hour:$minute';
  }

  /// Get short date
  String get shortDate {
    final day = transactionDate.day.toString().padLeft(2, '0');
    final month = transactionDate.month.toString().padLeft(2, '0');
    final year = transactionDate.year;
    return '$day/$month/$year';
  }

  /// Format number with thousand separator
  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  TransactionEntity copyWith({
    String? id,
    String? transactionNumber,
    DateTime? transactionDate,
    double? subtotal,
    double? discountAmount,
    double? discountPercent,
    double? taxAmount,
    double? taxPercent,
    double? totalAmount,
    PaymentMethod? paymentMethod,
    PaymentStatus? paymentStatus,
    String? customerName,
    String? customerPhone,
    String? notes,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<TransactionItemEntity>? items,
  }) {
    return TransactionEntity(
      id: id ?? this.id,
      transactionNumber: transactionNumber ?? this.transactionNumber,
      transactionDate: transactionDate ?? this.transactionDate,
      subtotal: subtotal ?? this.subtotal,
      discountAmount: discountAmount ?? this.discountAmount,
      discountPercent: discountPercent ?? this.discountPercent,
      taxAmount: taxAmount ?? this.taxAmount,
      taxPercent: taxPercent ?? this.taxPercent,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      notes: notes ?? this.notes,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      items: items ?? this.items,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TransactionEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
