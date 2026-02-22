import 'package:pos_app/domain/entities/product_entity.dart';

/// Product model for data layer with serialization
class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.name,
    required super.price,
    required super.stock,
    super.category,
    super.imagePath,
    super.description,
    super.sku,
    super.barcode,
    super.costPrice,
    super.minStock,
    super.isActive = true,
    required super.createdAt,
    required super.updatedAt,
  });

  /// Create from database map
  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as String,
      name: map['name'] as String,
      price: (map['price'] as num).toDouble(),
      stock: map['stock'] as int,
      category: map['category_id'] as String?,
      imagePath: map['image_path'] as String?,
      description: map['description'] as String?,
      sku: map['sku'] as String?,
      barcode: map['barcode'] as String?,
      costPrice: map['cost_price'] != null
          ? (map['cost_price'] as num).toDouble()
          : null,
      minStock: map['min_stock'] as int?,
      isActive: (map['is_active'] as int?) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  /// Create from entity
  factory ProductModel.fromEntity(ProductEntity entity) {
    return ProductModel(
      id: entity.id,
      name: entity.name,
      price: entity.price,
      stock: entity.stock,
      category: entity.category,
      imagePath: entity.imagePath,
      description: entity.description,
      sku: entity.sku,
      barcode: entity.barcode,
      costPrice: entity.costPrice,
      minStock: entity.minStock,
      isActive: entity.isActive,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  /// Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'stock': stock,
      'category_id': category,
      'image_path': imagePath,
      'description': description,
      'sku': sku,
      'barcode': barcode,
      'cost_price': costPrice,
      'min_stock': minStock,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Convert to entity
  ProductEntity toEntity() {
    return ProductEntity(
      id: id,
      name: name,
      price: price,
      stock: stock,
      category: category,
      imagePath: imagePath,
      description: description,
      sku: sku,
      barcode: barcode,
      costPrice: costPrice,
      minStock: minStock,
      isActive: isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  ProductModel copyWith({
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
    return ProductModel(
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
}
