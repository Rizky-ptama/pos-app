import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_app/core/database/database_service.dart';
import 'package:pos_app/data/datasources/product_local_datasource.dart';
import 'package:pos_app/data/repositories/product_repository_impl.dart';
import 'package:pos_app/domain/entities/product_entity.dart';
import 'package:pos_app/domain/repositories/product_repository.dart';
import 'package:pos_app/features/products/presentation/providers/product_state.dart';
import 'package:uuid/uuid.dart';

/// Database service provider
final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});

/// Product local datasource provider
final productLocalDatasourceProvider = Provider<ProductLocalDatasource>((ref) {
  final databaseService = ref.watch(databaseServiceProvider);
  return ProductLocalDatasource(databaseService);
});

/// Product repository provider
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final datasource = ref.watch(productLocalDatasourceProvider);
  return ProductRepositoryImpl(datasource);
});

/// Product list controller
class ProductListController extends StateNotifier<ProductListState> {
  ProductListController(this._repository) : super(const ProductListState());

  final ProductRepository _repository;

  /// Load all products
  Future<void> loadProducts() async {
    state = state.copyWith(status: ProductStatus.loading);

    try {
      final products = await _repository.getProducts();
      state = state.copyWith(
        status: ProductStatus.loaded,
        products: products,
      );
    } catch (e) {
      state = state.copyWith(
        status: ProductStatus.error,
        errorMessage: 'Gagal memuat produk: ${e.toString()}',
      );
    }
  }

  /// Search products
  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  /// Clear search
  void clearSearch() {
    state = state.copyWith(searchQuery: '');
  }

  /// Set view mode (list/grid)
  void setViewMode(ProductViewMode viewMode) {
    state = state.copyWith(viewMode: viewMode);
  }

  /// Set category filter
  void setCategoryFilter(String? category) {
    if (category == null) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(selectedCategory: category);
    }
  }

  /// Set price range filter
  void setPriceRangeFilter(double? minPrice, double? maxPrice) {
    if (minPrice == null && maxPrice == null) {
      state = state.copyWith(clearPriceRange: true);
    } else {
      state = state.copyWith(minPrice: minPrice, maxPrice: maxPrice);
    }
  }

  /// Set stock filter
  void setStockFilter(StockFilter stockFilter) {
    state = state.copyWith(stockFilter: stockFilter);
  }

  /// Apply all filters at once
  void applyFilters({
    ProductViewMode? viewMode,
    String? category,
    double? minPrice,
    double? maxPrice,
    StockFilter? stockFilter,
    bool clearCategory = false,
    bool clearPriceRange = false,
  }) {
    state = state.copyWith(
      viewMode: viewMode,
      selectedCategory: category,
      minPrice: minPrice,
      maxPrice: maxPrice,
      stockFilter: stockFilter,
      clearCategory: clearCategory,
      clearPriceRange: clearPriceRange,
    );
  }

  /// Clear all filters
  void clearAllFilters() {
    state = state.copyWith(
      clearCategory: true,
      clearPriceRange: true,
      stockFilter: StockFilter.all,
    );
  }

  /// Refresh products after add/edit/delete
  Future<void> refresh() async {
    await loadProducts();
  }

  /// Remove product from local state (optimistic update)
  void removeProduct(String id) {
    final updatedProducts = state.products.where((p) => p.id != id).toList();
    state = state.copyWith(products: updatedProducts);
  }

  /// Add product to local state (optimistic update)
  void addProductToState(ProductEntity product) {
    final updatedProducts = [product, ...state.products];
    state = state.copyWith(products: updatedProducts);
  }

  /// Update product in local state (optimistic update)
  void updateProductInState(ProductEntity product) {
    final updatedProducts = state.products.map((p) {
      return p.id == product.id ? product : p;
    }).toList();
    state = state.copyWith(products: updatedProducts);
  }
}

/// Product list provider
final productListProvider =
    StateNotifierProvider<ProductListController, ProductListState>((ref) {
  final repository = ref.watch(productRepositoryProvider);
  return ProductListController(repository);
});

/// Product operation controller for add/edit/delete
class ProductOperationController extends StateNotifier<ProductOperationState> {
  ProductOperationController(this._repository)
      : super(const ProductOperationState());

  final ProductRepository _repository;

  /// Add new product
  Future<bool> addProduct({
    required String name,
    required double price,
    required int stock,
    String? category,
    String? imagePath,
  }) async {
    state = state.copyWith(status: ProductOperationStatus.loading);

    try {
      final now = DateTime.now();
      final product = ProductEntity(
        id: const Uuid().v4(),
        name: name.trim(),
        price: price,
        stock: stock,
        category: category,
        imagePath: imagePath,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );

      await _repository.addProduct(product);

      state = state.copyWith(
        status: ProductOperationStatus.success,
        product: product,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        status: ProductOperationStatus.error,
        errorMessage: 'Gagal menambah produk: ${e.toString()}',
      );
      return false;
    }
  }

  /// Update existing product
  Future<bool> updateProduct(ProductEntity product) async {
    state = state.copyWith(status: ProductOperationStatus.loading);

    try {
      final updatedProduct = product.copyWith(
        updatedAt: DateTime.now(),
      );

      await _repository.updateProduct(updatedProduct);

      state = state.copyWith(
        status: ProductOperationStatus.success,
        product: updatedProduct,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        status: ProductOperationStatus.error,
        errorMessage: 'Gagal mengupdate produk: ${e.toString()}',
      );
      return false;
    }
  }

  /// Delete product
  Future<bool> deleteProduct(String id) async {
    state = state.copyWith(status: ProductOperationStatus.loading);

    try {
      await _repository.deleteProduct(id);

      state = state.copyWith(status: ProductOperationStatus.success);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: ProductOperationStatus.error,
        errorMessage: 'Gagal menghapus produk: ${e.toString()}',
      );
      return false;
    }
  }

  /// Reset state
  void reset() {
    state = const ProductOperationState();
  }
}

/// Product operation provider
final productOperationProvider =
    StateNotifierProvider<ProductOperationController, ProductOperationState>(
        (ref) {
  final repository = ref.watch(productRepositoryProvider);
  return ProductOperationController(repository);
});

/// Single product provider (for edit page)
final productByIdProvider =
    FutureProvider.family<ProductEntity?, String>((ref, id) async {
  final repository = ref.watch(productRepositoryProvider);
  return repository.getProductById(id);
});

/// Product count provider
final productCountProvider = FutureProvider<int>((ref) async {
  final repository = ref.watch(productRepositoryProvider);
  return repository.getProductCount();
});

/// Low stock products provider
final lowStockProductsProvider =
    FutureProvider<List<ProductEntity>>((ref) async {
  final repository = ref.watch(productRepositoryProvider);
  return repository.getLowStockProducts();
});
