import 'package:pos_app/domain/entities/product_entity.dart';

/// Cart item representing a product in cart with quantity
class CartItem {
  const CartItem({
    required this.product,
    required this.quantity,
  });

  final ProductEntity product;
  final int quantity;

  /// Get subtotal for this item
  double get subtotal => product.price * quantity;

  /// Get formatted subtotal
  String get formattedSubtotal => 'Rp ${_formatNumber(subtotal.toInt())}';

  /// Format number with thousand separator
  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  CartItem copyWith({
    ProductEntity? product,
    int? quantity,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItem && other.product.id == product.id;
  }

  @override
  int get hashCode => product.id.hashCode;
}

/// Cart state containing all cart items
class CartState {
  const CartState({
    this.items = const [],
  });

  final List<CartItem> items;

  /// Check if cart is empty
  bool get isEmpty => items.isEmpty;

  /// Check if cart has items
  bool get isNotEmpty => items.isNotEmpty;

  /// Get total item count (sum of quantities)
  int get totalItemCount => items.fold(0, (sum, item) => sum + item.quantity);

  /// Get unique product count
  int get uniqueProductCount => items.length;

  /// Get cart total
  double get total => items.fold(0, (sum, item) => sum + item.subtotal);

  /// Get formatted total
  String get formattedTotal => 'Rp ${_formatNumber(total.toInt())}';

  /// Check if product is in cart
  bool containsProduct(String productId) {
    return items.any((item) => item.product.id == productId);
  }

  /// Get cart item by product ID
  CartItem? getItem(String productId) {
    try {
      return items.firstWhere((item) => item.product.id == productId);
    } catch (_) {
      return null;
    }
  }

  /// Get quantity for product
  int getQuantity(String productId) {
    return getItem(productId)?.quantity ?? 0;
  }

  /// Format number with thousand separator
  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  CartState copyWith({
    List<CartItem>? items,
  }) {
    return CartState(
      items: items ?? this.items,
    );
  }
}
