import 'package:pos_app/data/datasources/product_local_datasource.dart';
import 'package:pos_app/data/models/product_model.dart';
import 'package:pos_app/domain/entities/product_entity.dart';
import 'package:pos_app/domain/repositories/product_repository.dart';

/// Implementation of ProductRepository using local SQLite datasource
class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._localDatasource);

  final ProductLocalDatasource _localDatasource;

  @override
  Future<List<ProductEntity>> getProducts({
    int? limit,
    int? offset,
    bool activeOnly = true,
  }) async {
    final products = await _localDatasource.getProducts(
      limit: limit,
      offset: offset,
      activeOnly: activeOnly,
    );
    return products.map((model) => model.toEntity()).toList();
  }

  @override
  Future<ProductEntity?> getProductById(String id) async {
    final product = await _localDatasource.getProductById(id);
    return product?.toEntity();
  }

  @override
  Future<List<ProductEntity>> searchProducts(String query) async {
    if (query.trim().isEmpty) {
      return getProducts();
    }
    final products = await _localDatasource.searchProducts(query);
    return products.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<ProductEntity>> getProductsByCategory(String category) async {
    final products = await _localDatasource.getProductsByCategory(category);
    return products.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> addProduct(ProductEntity product) async {
    final model = ProductModel.fromEntity(product);
    await _localDatasource.insertProduct(model);
  }

  @override
  Future<void> updateProduct(ProductEntity product) async {
    final model = ProductModel.fromEntity(product);
    await _localDatasource.updateProduct(model);
  }

  @override
  Future<void> deleteProduct(String id) async {
    await _localDatasource.deleteProduct(id);
  }

  @override
  Future<int> getProductCount({bool activeOnly = true}) async {
    return _localDatasource.getProductCount(activeOnly: activeOnly);
  }

  @override
  Future<List<ProductEntity>> getLowStockProducts() async {
    final products = await _localDatasource.getLowStockProducts();
    return products.map((model) => model.toEntity()).toList();
  }

  @override
  Future<bool> productNameExists(String name, {String? excludeId}) async {
    return _localDatasource.productNameExists(name, excludeId: excludeId);
  }

  @override
  Future<bool> skuExists(String sku, {String? excludeId}) async {
    return _localDatasource.skuExists(sku, excludeId: excludeId);
  }

  @override
  Future<void> updateStock(String id, int newStock) async {
    await _localDatasource.updateStock(id, newStock);
  }

  @override
  Future<void> bulkDelete(List<String> ids) async {
    await _localDatasource.bulkDelete(ids);
  }
}
