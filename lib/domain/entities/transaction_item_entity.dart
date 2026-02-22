/// Transaction item entity representing a single item in a transaction
class TransactionItemEntity {
  const TransactionItemEntity({
    required this.id,
    required this.transactionId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
    this.productSku,
    this.discountAmount = 0,
    required this.createdAt,
  });

  final String id;
  final String transactionId;
  final String productId;
  final String productName;
  final String? productSku;
  final int quantity;
  final double unitPrice;
  final double discountAmount;
  final double subtotal;
  final DateTime createdAt;

  /// Get formatted unit price
  String get formattedUnitPrice => 'Rp ${_formatNumber(unitPrice.toInt())}';

  /// Get formatted subtotal
  String get formattedSubtotal => 'Rp ${_formatNumber(subtotal.toInt())}';

  /// Format number with thousand separator
  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  TransactionItemEntity copyWith({
    String? id,
    String? transactionId,
    String? productId,
    String? productName,
    String? productSku,
    int? quantity,
    double? unitPrice,
    double? discountAmount,
    double? subtotal,
    DateTime? createdAt,
  }) {
    return TransactionItemEntity(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      productSku: productSku ?? this.productSku,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      discountAmount: discountAmount ?? this.discountAmount,
      subtotal: subtotal ?? this.subtotal,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TransactionItemEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
