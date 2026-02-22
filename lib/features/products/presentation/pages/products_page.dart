import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos_app/core/constants/app_constants.dart';
import 'package:pos_app/features/products/presentation/providers/product_provider.dart';
import 'package:pos_app/features/products/presentation/providers/product_state.dart';
import 'package:pos_app/features/products/presentation/widgets/product_card.dart';
import 'package:pos_app/features/products/presentation/widgets/product_empty_state.dart';
import 'package:pos_app/features/products/presentation/widgets/product_search_bar.dart';

/// Input formatter for thousand separator
class _ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Remove all non-digits
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.isEmpty) {
      return const TextEditingValue(text: '');
    }

    // Format with thousand separator
    final formatted = digitsOnly.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Main products list page
class ProductsPage extends ConsumerStatefulWidget {
  const ProductsPage({super.key});

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  @override
  void initState() {
    super.initState();
    // Load products when page loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(productListProvider.notifier).loadProducts();
    });
  }

  void _navigateToAddProduct() {
    context.push('/products/add');
  }

  void _navigateToEditProduct(String id) {
    context.push('/products/edit/$id');
  }

  Future<void> _deleteProduct(String id, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Apakah Anda yakin ingin menghapus "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final success =
          await ref.read(productOperationProvider.notifier).deleteProduct(id);

      if (success && mounted) {
        ref.read(productListProvider.notifier).removeProduct(id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Produk berhasil dihapus'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _showFilterBottomSheet() {
    final productState = ref.read(productListProvider);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _FilterBottomSheet(
        initialViewMode: productState.viewMode,
        initialCategory: productState.selectedCategory,
        initialMinPrice: productState.minPrice,
        initialMaxPrice: productState.maxPrice,
        initialStockFilter: productState.stockFilter,
        onApply: (viewMode, category, minPrice, maxPrice, stockFilter) {
          ref.read(productListProvider.notifier).applyFilters(
                viewMode: viewMode,
                category: category,
                minPrice: minPrice,
                maxPrice: maxPrice,
                stockFilter: stockFilter,
                clearCategory: category == null,
                clearPriceRange: minPrice == null && maxPrice == null,
              );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productListProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Produk'),
        actions: [
          if (productState.hasProducts)
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: _showFilterBottomSheet,
                  tooltip: 'Filter',
                ),
                if (productState.hasActiveFilters)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
      body: _buildBody(productState, theme),
      floatingActionButton: productState.hasProducts
          ? FloatingActionButton(
              onPressed: _navigateToAddProduct,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildBody(ProductListState productState, ThemeData theme) {
    // Loading state
    if (productState.isLoading && productState.products.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    // Error state
    if (productState.hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              productState.errorMessage ?? 'Terjadi kesalahan',
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () =>
                  ref.read(productListProvider.notifier).loadProducts(),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    // Empty state
    if (productState.isEmpty) {
      return ProductEmptyState(
        onAddProduct: _navigateToAddProduct,
      );
    }

    // Product list
    return RefreshIndicator(
      onRefresh: () => ref.read(productListProvider.notifier).refresh(),
      child: Column(
        children: [
          // Search bar
          ProductSearchBar(
            onSearch: (query) {
              ref.read(productListProvider.notifier).setSearchQuery(query);
            },
            onClear: () {
              ref.read(productListProvider.notifier).clearSearch();
            },
          ),

          // Product count and active filters indicator
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingM,
            ),
            child: Row(
              children: [
                Text(
                  '${productState.filteredProducts.length} produk',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (productState.hasActiveFilters) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.filter_alt,
                          size: 12,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Filter aktif',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      ref.read(productListProvider.notifier).clearAllFilters();
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 0),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Reset',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Product list/grid
          Expanded(
            child: productState.filteredProducts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 64,
                          color: theme.colorScheme.outline,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Produk tidak ditemukan',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (productState.hasActiveFilters) ...[
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              ref
                                  .read(productListProvider.notifier)
                                  .clearAllFilters();
                            },
                            child: const Text('Reset Filter'),
                          ),
                        ],
                      ],
                    ),
                  )
                : productState.viewMode == ProductViewMode.grid
                    ? _buildGridView(productState, theme)
                    : _buildListView(productState),
          ),
        ],
      ),
    );
  }

  Widget _buildListView(ProductListState productState) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: productState.filteredProducts.length,
      itemBuilder: (context, index) {
        final product = productState.filteredProducts[index];
        return ProductCard(
          product: product,
          onTap: () => _navigateToEditProduct(product.id),
          onEdit: () => _navigateToEditProduct(product.id),
          onDelete: () => _deleteProduct(product.id, product.name),
        );
      },
    );
  }

  Widget _buildGridView(ProductListState productState, ThemeData theme) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: productState.filteredProducts.length,
      itemBuilder: (context, index) {
        final product = productState.filteredProducts[index];
        return _ProductGridCard(
          product: product,
          onTap: () => _navigateToEditProduct(product.id),
        );
      },
    );
  }
}

/// Grid card for product
class _ProductGridCard extends StatelessWidget {
  const _ProductGridCard({
    required this.product,
    required this.onTap,
  });

  final dynamic product;
  final VoidCallback onTap;

  String _formatCurrency(double amount) {
    final formatted = amount.toInt().toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    return 'Rp$formatted';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product image placeholder
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                color: colorScheme.surfaceContainerHighest,
                child: product.imagePath != null
                    ? Image.asset(
                        product.imagePath!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Center(
                          child: Icon(
                            Icons.inventory_2_outlined,
                            size: 48,
                            color: colorScheme.outline,
                          ),
                        ),
                      )
                    : Center(
                        child: Icon(
                          Icons.inventory_2_outlined,
                          size: 48,
                          color: colorScheme.outline,
                        ),
                      ),
              ),
            ),
            // Product info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Text(
                      _formatCurrency(product.price),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 14,
                          color: product.stock <= 0
                              ? colorScheme.error
                              : colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Stok: ${product.stock}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: product.stock <= 0
                                ? colorScheme.error
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Filter bottom sheet
class _FilterBottomSheet extends StatefulWidget {
  const _FilterBottomSheet({
    required this.initialViewMode,
    required this.initialCategory,
    required this.initialMinPrice,
    required this.initialMaxPrice,
    required this.initialStockFilter,
    required this.onApply,
  });

  final ProductViewMode initialViewMode;
  final String? initialCategory;
  final double? initialMinPrice;
  final double? initialMaxPrice;
  final StockFilter initialStockFilter;
  final void Function(
    ProductViewMode viewMode,
    String? category,
    double? minPrice,
    double? maxPrice,
    StockFilter stockFilter,
  ) onApply;

  @override
  State<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<_FilterBottomSheet> {
  late ProductViewMode _viewMode;
  late String? _selectedCategory;
  late StockFilter _stockFilter;
  final _minPriceController = TextEditingController();
  final _maxPriceController = TextEditingController();

  String _formatWithThousandSeparator(int value) {
    return value.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  @override
  void initState() {
    super.initState();
    _viewMode = widget.initialViewMode;
    _selectedCategory = widget.initialCategory;
    _stockFilter = widget.initialStockFilter;
    if (widget.initialMinPrice != null) {
      _minPriceController.text =
          _formatWithThousandSeparator(widget.initialMinPrice!.toInt());
    }
    if (widget.initialMaxPrice != null) {
      _maxPriceController.text =
          _formatWithThousandSeparator(widget.initialMaxPrice!.toInt());
    }
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    // Remove thousand separator dots before parsing
    final minPriceText = _minPriceController.text.replaceAll('.', '');
    final maxPriceText = _maxPriceController.text.replaceAll('.', '');

    final minPrice = minPriceText.isEmpty ? null : double.tryParse(minPriceText);
    final maxPrice = maxPriceText.isEmpty ? null : double.tryParse(maxPriceText);

    widget.onApply(
      _viewMode,
      _selectedCategory,
      minPrice,
      maxPrice,
      _stockFilter,
    );
    Navigator.pop(context);
  }

  void _resetFilters() {
    setState(() {
      _viewMode = ProductViewMode.list;
      _selectedCategory = null;
      _stockFilter = StockFilter.all;
      _minPriceController.clear();
      _maxPriceController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Filter Produk',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: _resetFilters,
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // Filter content
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  children: [
                    // View Mode
                    Text(
                      'Tampilan',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _ViewModeChip(
                            icon: Icons.view_list,
                            label: 'List',
                            isSelected: _viewMode == ProductViewMode.list,
                            onTap: () {
                              setState(() => _viewMode = ProductViewMode.list);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ViewModeChip(
                            icon: Icons.grid_view,
                            label: 'Grid',
                            isSelected: _viewMode == ProductViewMode.grid,
                            onTap: () {
                              setState(() => _viewMode = ProductViewMode.grid);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Category
                    Text(
                      'Kategori',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _CategoryChip(
                          label: 'Semua',
                          isSelected: _selectedCategory == null,
                          onTap: () {
                            setState(() => _selectedCategory = null);
                          },
                        ),
                        ...AppConstants.productCategories.map((category) {
                          return _CategoryChip(
                            label: category,
                            isSelected: _selectedCategory == category,
                            onTap: () {
                              setState(() => _selectedCategory = category);
                            },
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Price Range
                    Text(
                      'Range Harga',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _minPriceController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              _ThousandsSeparatorInputFormatter(),
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Min',
                              prefixText: 'Rp ',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            '-',
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _maxPriceController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              _ThousandsSeparatorInputFormatter(),
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Max',
                              prefixText: 'Rp ',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Stock Filter
                    Text(
                      'Stok',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _StockChip(
                          label: 'Semua',
                          isSelected: _stockFilter == StockFilter.all,
                          onTap: () {
                            setState(() => _stockFilter = StockFilter.all);
                          },
                        ),
                        _StockChip(
                          label: 'Stok 0',
                          isSelected: _stockFilter == StockFilter.zero,
                          onTap: () {
                            setState(() => _stockFilter = StockFilter.zero);
                          },
                        ),
                        _StockChip(
                          label: '< 50',
                          isSelected: _stockFilter == StockFilter.lessThan50,
                          onTap: () {
                            setState(
                              () => _stockFilter = StockFilter.lessThan50,
                            );
                          },
                        ),
                        _StockChip(
                          label: '> 50',
                          isSelected: _stockFilter == StockFilter.moreThan50,
                          onTap: () {
                            setState(
                              () => _stockFilter = StockFilter.moreThan50,
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),

              // Apply button
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _applyFilters,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Terapkan Filter'),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// View mode chip
class _ViewModeChip extends StatelessWidget {
  const _ViewModeChip({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primary
              : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.outline.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected
                  ? colorScheme.onPrimary
                  : colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: isSelected
                    ? colorScheme.onPrimary
                    : colorScheme.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Category chip
class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: colorScheme.primary,
      checkmarkColor: colorScheme.onPrimary,
      labelStyle: TextStyle(
        color: isSelected ? colorScheme.onPrimary : colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Stock chip
class _StockChip extends StatelessWidget {
  const _StockChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: colorScheme.primary,
      labelStyle: TextStyle(
        color: isSelected ? colorScheme.onPrimary : colorScheme.onSurfaceVariant,
      ),
    );
  }
}
