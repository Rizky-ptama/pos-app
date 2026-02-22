/// Product entity representing core business logic
class ProductEntity {
  const ProductEntity({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    this.category,
    this.imagePath,
    this.description,
    this.sku,
    this.barcode,
    this.costPrice,
    this.minStock,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final double price;
  final int stock;
  final String? category;
  final String? imagePath;
  final String? description;
  final String? sku;
  final String? barcode;
  final double? costPrice;
  final int? minStock;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Check if stock is low (below minimum stock threshold)
  bool get isLowStock => minStock != null && stock <= minStock!;

  /// Check if out of stock
  bool get isOutOfStock => stock <= 0;

  /// Get formatted price for display
  String get formattedPrice => 'Rp ${_formatNumber(price.toInt())}';

  /// Get formatted cost price for display
  String? get formattedCostPrice =>
      costPrice != null ? 'Rp ${_formatNumber(costPrice!.toInt())}' : null;

  /// Get profit margin
  double? get profitMargin {
    if (costPrice == null || costPrice == 0) return null;
    return ((price - costPrice!) / costPrice!) * 100;
  }

  /// Format number with thousand separator
  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  /// Create a copy with updated fields
  ProductEntity copyWith({
    String? id,
    String? name,
    double? price,
    int? stock,
    String? category,
    String? imagePath,
    String? description,
    String? sku,
    String? barcode,
    double? costPrice,
    int? minStock,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      category: category ?? this.category,
      imagePath: imagePath ?? this.imagePath,
      description: description ?? this.description,
      sku: sku ?? this.sku,
      barcode: barcode ?? this.barcode,
      costPrice: costPrice ?? this.costPrice,
      minStock: minStock ?? this.minStock,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ProductEntity(id: $id, name: $name, price: $price, stock: $stock)';
  }
}
