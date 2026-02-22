import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pos_app/core/constants/app_constants.dart';
import 'package:pos_app/domain/entities/product_entity.dart';

/// Product card for POS selection with add to cart functionality
class ProductSelectionCard extends StatelessWidget {
  const ProductSelectionCard({
    super.key,
    required this.product,
    required this.onAddToCart,
    this.cartQuantity = 0,
    this.canAdd = true,
  });

  final ProductEntity product;
  final VoidCallback onAddToCart;
  final int cartQuantity;
  final bool canAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isOutOfStock = product.stock <= 0;
    final allInCart = cartQuantity >= product.stock;

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingM,
        vertical: AppConstants.paddingXS,
      ),
      child: InkWell(
        onTap: isOutOfStock || allInCart ? null : onAddToCart,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          child: Row(
            children: [
              // Product Image
              _buildProductImage(theme),
              const SizedBox(width: AppConstants.paddingM),

              // Product Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name
                    Text(
                      product.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (product.sku != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        product.sku!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),

                    // Price
                    Text(
                      product.formattedPrice,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Stock info
                    Row(
                      children: [
                        _buildStockBadge(theme),
                        if (cartQuantity > 0) ...[
                          const SizedBox(width: 8),
                          _buildCartBadge(theme),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Add to Cart Button
              _buildAddButton(theme, isOutOfStock, allInCart),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductImage(ThemeData theme) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppConstants.radiusS),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppConstants.radiusS),
        child: product.imagePath != null && File(product.imagePath!).existsSync()
            ? Image.file(
                File(product.imagePath!),
                fit: BoxFit.cover,
              )
            : Icon(
                Icons.inventory_2_outlined,
                size: 32,
                color: theme.colorScheme.onSurfaceVariant,
              ),
      ),
    );
  }

  Widget _buildStockBadge(ThemeData theme) {
    final isLow = product.stock <= 5;
    final isOut = product.stock <= 0;

    Color bgColor;
    Color textColor;

    if (isOut) {
      bgColor = theme.colorScheme.errorContainer;
      textColor = theme.colorScheme.onErrorContainer;
    } else if (isLow) {
      bgColor = Colors.orange.shade100;
      textColor = Colors.orange.shade900;
    } else {
      bgColor = theme.colorScheme.surfaceContainerHighest;
      textColor = theme.colorScheme.onSurfaceVariant;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isOut ? 'Habis' : 'Stok: ${product.stock}',
        style: theme.textTheme.labelSmall?.copyWith(
          color: textColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildCartBadge(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'Di keranjang: $cartQuantity',
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildAddButton(ThemeData theme, bool isOutOfStock, bool allInCart) {
    final colorScheme = theme.colorScheme;

    if (isOutOfStock) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          'Habis',
          style: theme.textTheme.labelMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    if (allInCart) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          Icons.check,
          size: 20,
          color: colorScheme.onPrimaryContainer,
        ),
      );
    }

    return FilledButton.tonal(
      onPressed: canAdd ? onAddToCart : null,
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.add, size: 18),
          SizedBox(width: 4),
          Text('Tambah'),
        ],
      ),
    );
  }
}
