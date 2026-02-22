import 'package:pos_app/domain/entities/product_entity.dart';

/// Product list state status
enum ProductStatus {
  initial,
  loading,
  loaded,
  error,
}

/// View mode for product list
enum ProductViewMode {
  list,
  grid,
}

/// Stock filter options
enum StockFilter {
  all,
  zero,
  lessThan50,
  moreThan50,
}

/// State for product list
class ProductListState {
  const ProductListState({
    this.status = ProductStatus.initial,
    this.products = const [],
    this.errorMessage,
    this.searchQuery = '',
    this.viewMode = ProductViewMode.list,
    this.selectedCategory,
    this.minPrice,
    this.maxPrice,
    this.stockFilter = StockFilter.all,
  });

  final ProductStatus status;
  final List<ProductEntity> products;
  final String? errorMessage;
  final String searchQuery;
  final ProductViewMode viewMode;
  final String? selectedCategory;
  final double? minPrice;
  final double? maxPrice;
  final StockFilter stockFilter;

  bool get isLoading => status == ProductStatus.loading;
  bool get hasError => status == ProductStatus.error;
  bool get isEmpty => products.isEmpty && status == ProductStatus.loaded;
  bool get hasProducts => products.isNotEmpty;
  bool get hasActiveFilters =>
      selectedCategory != null ||
      minPrice != null ||
      maxPrice != null ||
      stockFilter != StockFilter.all;

  /// Get filtered products based on search query and filters
  List<ProductEntity> get filteredProducts {
    var result = products;

    // Search filter
    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      result = result.where((p) => p.name.toLowerCase().contains(query)).toList();
    }

    // Category filter
    if (selectedCategory != null) {
      result = result.where((p) => p.category == selectedCategory).toList();
    }

    // Price range filter
    if (minPrice != null) {
      result = result.where((p) => p.price >= minPrice!).toList();
    }
    if (maxPrice != null) {
      result = result.where((p) => p.price <= maxPrice!).toList();
    }

    // Stock filter
    switch (stockFilter) {
      case StockFilter.zero:
        result = result.where((p) => p.stock == 0).toList();
        break;
      case StockFilter.lessThan50:
        result = result.where((p) => p.stock > 0 && p.stock < 50).toList();
        break;
      case StockFilter.moreThan50:
        result = result.where((p) => p.stock >= 50).toList();
        break;
      case StockFilter.all:
        break;
    }

    return result;
  }

  ProductListState copyWith({
    ProductStatus? status,
    List<ProductEntity>? products,
    String? errorMessage,
    String? searchQuery,
    ProductViewMode? viewMode,
    String? selectedCategory,
    double? minPrice,
    double? maxPrice,
    StockFilter? stockFilter,
    bool clearCategory = false,
    bool clearPriceRange = false,
  }) {
    return ProductListState(
      status: status ?? this.status,
      products: products ?? this.products,
      errorMessage: errorMessage ?? this.errorMessage,
      searchQuery: searchQuery ?? this.searchQuery,
      viewMode: viewMode ?? this.viewMode,
      selectedCategory: clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      minPrice: clearPriceRange ? null : (minPrice ?? this.minPrice),
      maxPrice: clearPriceRange ? null : (maxPrice ?? this.maxPrice),
      stockFilter: stockFilter ?? this.stockFilter,
    );
  }
}

/// State for single product operations (add/edit)
enum ProductOperationStatus {
  initial,
  loading,
  success,
  error,
}

class ProductOperationState {
  const ProductOperationState({
    this.status = ProductOperationStatus.initial,
    this.errorMessage,
    this.product,
  });

  final ProductOperationStatus status;
  final String? errorMessage;
  final ProductEntity? product;

  bool get isLoading => status == ProductOperationStatus.loading;
  bool get isSuccess => status == ProductOperationStatus.success;
  bool get hasError => status == ProductOperationStatus.error;

  ProductOperationState copyWith({
    ProductOperationStatus? status,
    String? errorMessage,
    ProductEntity? product,
  }) {
    return ProductOperationState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      product: product ?? this.product,
    );
  }
}
