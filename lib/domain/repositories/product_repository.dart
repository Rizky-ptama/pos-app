import 'package:pos_app/domain/entities/product_entity.dart';

/// Abstract repository interface for product operations
abstract class ProductRepository {
  /// Get all products with optional pagination
  Future<List<ProductEntity>> getProducts({
    int? limit,
    int? offset,
    bool activeOnly = true,
  });

  /// Get product by ID
  Future<ProductEntity?> getProductById(String id);

  /// Search products by name
  Future<List<ProductEntity>> searchProducts(String query);

  /// Get products by category
  Future<List<ProductEntity>> getProductsByCategory(String category);

  /// Add new product
  Future<void> addProduct(ProductEntity product);

  /// Update existing product
  Future<void> updateProduct(ProductEntity product);

  /// Delete product by ID
  Future<void> deleteProduct(String id);

  /// Get total product count
  Future<int> getProductCount({bool activeOnly = true});

  /// Get products with low stock
  Future<List<ProductEntity>> getLowStockProducts();

  /// Check if product name exists (for validation)
  Future<bool> productNameExists(String name, {String? excludeId});

  /// Check if SKU exists (for validation)
  Future<bool> skuExists(String sku, {String? excludeId});

  /// Update product stock
  Future<void> updateStock(String id, int newStock);

  /// Bulk delete products
  Future<void> bulkDelete(List<String> ids);
}
