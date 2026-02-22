import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_app/domain/entities/product_entity.dart';
import 'package:pos_app/features/transactions/presentation/providers/cart_state.dart';

/// Cart controller for managing cart state
class CartController extends StateNotifier<CartState> {
  CartController() : super(const CartState());

  /// Add product to cart
  void addProduct(ProductEntity product, {int quantity = 1}) {
    final existingIndex = state.items.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (existingIndex >= 0) {
      // Product exists, increase quantity
      final existingItem = state.items[existingIndex];
      final newQuantity = existingItem.quantity + quantity;

      // Check stock
      if (newQuantity > product.stock) {
        return; // Don't exceed stock
      }

      final updatedItems = [...state.items];
      updatedItems[existingIndex] = existingItem.copyWith(quantity: newQuantity);
      state = state.copyWith(items: updatedItems);
    } else {
      // New product
      if (quantity > product.stock) {
        quantity = product.stock; // Limit to available stock
      }
      if (quantity <= 0) return;

      final newItem = CartItem(product: product, quantity: quantity);
      state = state.copyWith(items: [...state.items, newItem]);
    }
  }

  /// Remove product from cart
  void removeProduct(String productId) {
    final updatedItems = state.items
        .where((item) => item.product.id != productId)
        .toList();
    state = state.copyWith(items: updatedItems);
  }

  /// Increase quantity for product
  void increaseQuantity(String productId) {
    final index = state.items.indexWhere(
      (item) => item.product.id == productId,
    );

    if (index < 0) return;

    final item = state.items[index];
    // Check stock
    if (item.quantity >= item.product.stock) {
      return; // Don't exceed stock
    }

    final updatedItems = [...state.items];
    updatedItems[index] = item.copyWith(quantity: item.quantity + 1);
    state = state.copyWith(items: updatedItems);
  }

  /// Decrease quantity for product
  void decreaseQuantity(String productId) {
    final index = state.items.indexWhere(
      (item) => item.product.id == productId,
    );

    if (index < 0) return;

    final item = state.items[index];
    if (item.quantity <= 1) {
      // Remove item if quantity would be 0
      removeProduct(productId);
      return;
    }

    final updatedItems = [...state.items];
    updatedItems[index] = item.copyWith(quantity: item.quantity - 1);
    state = state.copyWith(items: updatedItems);
  }

  /// Set specific quantity for product
  void setQuantity(String productId, int quantity) {
    final index = state.items.indexWhere(
      (item) => item.product.id == productId,
    );

    if (index < 0) return;

    final item = state.items[index];

    // Validate quantity
    if (quantity <= 0) {
      removeProduct(productId);
      return;
    }

    if (quantity > item.product.stock) {
      quantity = item.product.stock;
    }

    final updatedItems = [...state.items];
    updatedItems[index] = item.copyWith(quantity: quantity);
    state = state.copyWith(items: updatedItems);
  }

  /// Clear all items from cart
  void clearCart() {
    state = const CartState();
  }

  /// Check if product can be added (has stock)
  bool canAddProduct(ProductEntity product) {
    if (product.stock <= 0) return false;

    final existingItem = state.getItem(product.id);
    if (existingItem != null) {
      return existingItem.quantity < product.stock;
    }
    return true;
  }

  /// Get remaining stock for product (considering cart)
  int getRemainingStock(ProductEntity product) {
    final inCart = state.getQuantity(product.id);
    return product.stock - inCart;
  }
}

/// Cart provider
final cartProvider = StateNotifierProvider<CartController, CartState>((ref) {
  return CartController();
});

/// Cart item count provider
final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).totalItemCount;
});

/// Cart total provider
final cartTotalProvider = Provider<double>((ref) {
  return ref.watch(cartProvider).total;
});

/// Cart is empty provider
final cartIsEmptyProvider = Provider<bool>((ref) {
  return ref.watch(cartProvider).isEmpty;
});
