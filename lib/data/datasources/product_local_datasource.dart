import 'package:pos_app/core/database/database_service.dart';
import 'package:pos_app/data/models/product_model.dart';

/// Local data source for product SQLite operations
class ProductLocalDatasource {
  ProductLocalDatasource(this._databaseService);

  final DatabaseService _databaseService;

  /// Get all products with optional pagination
  Future<List<ProductModel>> getProducts({
    int? limit,
    int? offset,
    bool activeOnly = true,
  }) async {
    final db = await _databaseService.database;

    final StringBuffer query = StringBuffer('SELECT * FROM products');
    final List<Object?> args = [];

    if (activeOnly) {
      query.write(' WHERE is_active = 1');
    }

    query.write(' ORDER BY created_at DESC');

    if (limit != null) {
      query.write(' LIMIT ?');
      args.add(limit);
    }

    if (offset != null) {
      query.write(' OFFSET ?');
      args.add(offset);
    }

    final results = await db.rawQuery(query.toString(), args);
    return results.map((map) => ProductModel.fromMap(map)).toList();
  }

  /// Get product by ID
  Future<ProductModel?> getProductById(String id) async {
    final db = await _databaseService.database;
    final results = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (results.isEmpty) return null;
    return ProductModel.fromMap(results.first);
  }

  /// Search products by name
  Future<List<ProductModel>> searchProducts(String query) async {
    final db = await _databaseService.database;
    final searchTerm = '%$query%';

    final results = await db.query(
      'products',
      where: 'name LIKE ? AND is_active = 1',
      whereArgs: [searchTerm],
      orderBy: 'name ASC',
    );

    return results.map((map) => ProductModel.fromMap(map)).toList();
  }

  /// Get products by category
  Future<List<ProductModel>> getProductsByCategory(String category) async {
    final db = await _databaseService.database;
    final results = await db.query(
      'products',
      where: 'category_id = ? AND is_active = 1',
      whereArgs: [category],
      orderBy: 'name ASC',
    );

    return results.map((map) => ProductModel.fromMap(map)).toList();
  }

  /// Insert new product
  Future<void> insertProduct(ProductModel product) async {
    final db = await _databaseService.database;
    await db.insert('products', product.toMap());
  }

  /// Update existing product
  Future<void> updateProduct(ProductModel product) async {
    final db = await _databaseService.database;
    await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  /// Delete product by ID
  Future<void> deleteProduct(String id) async {
    final db = await _databaseService.database;
    await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Get total product count
  Future<int> getProductCount({bool activeOnly = true}) async {
    final db = await _databaseService.database;

    final query = activeOnly
        ? 'SELECT COUNT(*) as count FROM products WHERE is_active = 1'
        : 'SELECT COUNT(*) as count FROM products';

    final results = await db.rawQuery(query);
    return results.first['count'] as int;
  }

  /// Get products with low stock
  Future<List<ProductModel>> getLowStockProducts() async {
    final db = await _databaseService.database;
    final results = await db.rawQuery('''
      SELECT * FROM products
      WHERE is_active = 1
        AND min_stock IS NOT NULL
        AND stock <= min_stock
      ORDER BY stock ASC
    ''');

    return results.map((map) => ProductModel.fromMap(map)).toList();
  }

  /// Check if product name exists
  Future<bool> productNameExists(String name, {String? excludeId}) async {
    final db = await _databaseService.database;

    final StringBuffer query = StringBuffer(
      'SELECT COUNT(*) as count FROM products WHERE LOWER(name) = LOWER(?)',
    );
    final List<Object?> args = [name];

    if (excludeId != null) {
      query.write(' AND id != ?');
      args.add(excludeId);
    }

    final results = await db.rawQuery(query.toString(), args);
    final count = results.first['count'] as int;
    return count > 0;
  }

  /// Check if SKU exists
  Future<bool> skuExists(String sku, {String? excludeId}) async {
    final db = await _databaseService.database;

    final StringBuffer query = StringBuffer(
      'SELECT COUNT(*) as count FROM products WHERE sku = ?',
    );
    final List<Object?> args = [sku];

    if (excludeId != null) {
      query.write(' AND id != ?');
      args.add(excludeId);
    }

    final results = await db.rawQuery(query.toString(), args);
    final count = results.first['count'] as int;
    return count > 0;
  }

  /// Update product stock
  Future<void> updateStock(String id, int newStock) async {
    final db = await _databaseService.database;
    await db.update(
      'products',
      {
        'stock': newStock,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Bulk delete products
  Future<void> bulkDelete(List<String> ids) async {
    if (ids.isEmpty) return;

    final db = await _databaseService.database;
    final placeholders = List.filled(ids.length, '?').join(',');

    await db.rawDelete(
      'DELETE FROM products WHERE id IN ($placeholders)',
      ids,
    );
  }
}
