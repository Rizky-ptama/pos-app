import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_app/core/database/database_service.dart';
import 'package:pos_app/data/datasources/transaction_local_datasource.dart';
import 'package:pos_app/data/repositories/transaction_repository_impl.dart';
import 'package:pos_app/domain/entities/transaction_entity.dart';
import 'package:pos_app/domain/entities/transaction_item_entity.dart';
import 'package:pos_app/domain/repositories/transaction_repository.dart';
import 'package:pos_app/features/transactions/presentation/providers/cart_provider.dart';
import 'package:pos_app/features/transactions/presentation/providers/cart_state.dart';
import 'package:uuid/uuid.dart';

/// Transaction local datasource provider
final transactionLocalDatasourceProvider = Provider<TransactionLocalDatasource>((ref) {
  final databaseService = DatabaseService();
  return TransactionLocalDatasource(databaseService);
});

/// Transaction repository provider
final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  final datasource = ref.watch(transactionLocalDatasourceProvider);
  return TransactionRepositoryImpl(datasource);
});

/// Checkout state
enum CheckoutStatus {
  initial,
  processing,
  success,
  error,
}

class CheckoutState {
  const CheckoutState({
    this.status = CheckoutStatus.initial,
    this.transaction,
    this.errorMessage,
  });

  final CheckoutStatus status;
  final TransactionEntity? transaction;
  final String? errorMessage;

  bool get isProcessing => status == CheckoutStatus.processing;
  bool get isSuccess => status == CheckoutStatus.success;
  bool get hasError => status == CheckoutStatus.error;

  CheckoutState copyWith({
    CheckoutStatus? status,
    TransactionEntity? transaction,
    String? errorMessage,
  }) {
    return CheckoutState(
      status: status ?? this.status,
      transaction: transaction ?? this.transaction,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

/// Checkout controller
class CheckoutController extends StateNotifier<CheckoutState> {
  CheckoutController(this._repository, this._cartController)
      : super(const CheckoutState());

  final TransactionRepository _repository;
  final CartController _cartController;

  /// Process checkout
  Future<bool> checkout({
    required PaymentMethod paymentMethod,
    String? customerName,
    String? notes,
  }) async {
    final cart = _cartController.state;

    if (cart.isEmpty) {
      state = state.copyWith(
        status: CheckoutStatus.error,
        errorMessage: 'Keranjang kosong',
      );
      return false;
    }

    state = state.copyWith(status: CheckoutStatus.processing);

    try {
      // Generate transaction number
      final transactionNumber = await _repository.generateTransactionNumber();

      // Create transaction items
      final now = DateTime.now();
      final items = cart.items.map((cartItem) {
        return TransactionItemEntity(
          id: const Uuid().v4(),
          transactionId: '', // Will be set below
          productId: cartItem.product.id,
          productName: cartItem.product.name,
          productSku: cartItem.product.sku,
          quantity: cartItem.quantity,
          unitPrice: cartItem.product.price,
          subtotal: cartItem.subtotal,
          createdAt: now,
        );
      }).toList();

      // Create transaction
      final transactionId = const Uuid().v4();
      final transaction = TransactionEntity(
        id: transactionId,
        transactionNumber: transactionNumber,
        transactionDate: now,
        subtotal: cart.total,
        totalAmount: cart.total,
        paymentMethod: paymentMethod,
        paymentStatus: PaymentStatus.completed,
        customerName: customerName,
        notes: notes,
        createdAt: now,
        updatedAt: now,
        items: items.map((item) => item.copyWith(transactionId: transactionId)).toList(),
      );

      // Save transaction
      final savedTransaction = await _repository.createTransaction(transaction);

      // Clear cart
      _cartController.clearCart();

      state = state.copyWith(
        status: CheckoutStatus.success,
        transaction: savedTransaction,
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        status: CheckoutStatus.error,
        errorMessage: 'Gagal memproses pembayaran: ${e.toString()}',
      );
      return false;
    }
  }

  /// Reset state
  void reset() {
    state = const CheckoutState();
  }
}

/// Checkout provider
final checkoutProvider = StateNotifierProvider<CheckoutController, CheckoutState>((ref) {
  final repository = ref.watch(transactionRepositoryProvider);
  final cartController = ref.watch(cartProvider.notifier);
  return CheckoutController(repository, cartController);
});

/// Transaction list state
enum TransactionListStatus {
  initial,
  loading,
  loaded,
  error,
}

class TransactionListState {
  const TransactionListState({
    this.status = TransactionListStatus.initial,
    this.transactions = const [],
    this.errorMessage,
    this.startDate,
    this.endDate,
  });

  final TransactionListStatus status;
  final List<TransactionEntity> transactions;
  final String? errorMessage;
  final DateTime? startDate;
  final DateTime? endDate;

  bool get isLoading => status == TransactionListStatus.loading;
  bool get hasError => status == TransactionListStatus.error;
  bool get isEmpty => transactions.isEmpty && status == TransactionListStatus.loaded;
  bool get hasDateFilter => startDate != null && endDate != null;

  TransactionListState copyWith({
    TransactionListStatus? status,
    List<TransactionEntity>? transactions,
    String? errorMessage,
    DateTime? startDate,
    DateTime? endDate,
    bool clearDateFilter = false,
  }) {
    return TransactionListState(
      status: status ?? this.status,
      transactions: transactions ?? this.transactions,
      errorMessage: errorMessage ?? this.errorMessage,
      startDate: clearDateFilter ? null : (startDate ?? this.startDate),
      endDate: clearDateFilter ? null : (endDate ?? this.endDate),
    );
  }
}

/// Transaction list controller
class TransactionListController extends StateNotifier<TransactionListState> {
  TransactionListController(this._repository) : super(const TransactionListState());

  final TransactionRepository _repository;

  /// Load transactions
  Future<void> loadTransactions() async {
    state = state.copyWith(status: TransactionListStatus.loading, clearDateFilter: true);

    try {
      final transactions = await _repository.getTransactions();
      state = state.copyWith(
        status: TransactionListStatus.loaded,
        transactions: transactions,
      );
    } catch (e) {
      state = state.copyWith(
        status: TransactionListStatus.error,
        errorMessage: 'Gagal memuat transaksi: ${e.toString()}',
      );
    }
  }

  /// Load today's transactions
  Future<void> loadTodayTransactions() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    state = state.copyWith(
      status: TransactionListStatus.loading,
      startDate: startOfDay,
      endDate: endOfDay,
    );

    try {
      final transactions = await _repository.getTodayTransactions();
      state = state.copyWith(
        status: TransactionListStatus.loaded,
        transactions: transactions,
      );
    } catch (e) {
      state = state.copyWith(
        status: TransactionListStatus.error,
        errorMessage: 'Gagal memuat transaksi: ${e.toString()}',
      );
    }
  }

  /// Load transactions by date range
  Future<void> loadTransactionsByDateRange(DateTime startDate, DateTime endDate) async {
    state = state.copyWith(
      status: TransactionListStatus.loading,
      startDate: startDate,
      endDate: endDate,
    );

    try {
      final transactions = await _repository.getTransactions(
        startDate: startDate,
        endDate: endDate,
      );
      state = state.copyWith(
        status: TransactionListStatus.loaded,
        transactions: transactions,
      );
    } catch (e) {
      state = state.copyWith(
        status: TransactionListStatus.error,
        errorMessage: 'Gagal memuat transaksi: ${e.toString()}',
      );
    }
  }

  /// Clear date filter and load all
  Future<void> clearDateFilter() async {
    await loadTransactions();
  }

  /// Refresh transactions (reload with current filter)
  Future<void> refresh() async {
    if (state.hasDateFilter) {
      await loadTransactionsByDateRange(state.startDate!, state.endDate!);
    } else {
      await loadTodayTransactions();
    }
  }
}

/// Transaction list provider
final transactionListProvider =
    StateNotifierProvider<TransactionListController, TransactionListState>((ref) {
  final repository = ref.watch(transactionRepositoryProvider);
  return TransactionListController(repository);
});

/// Today's sales total provider
final todaySalesTotalProvider = FutureProvider<double>((ref) async {
  final repository = ref.watch(transactionRepositoryProvider);
  return repository.getTodaySalesTotal();
});

/// Today's transaction count provider
final todayTransactionCountProvider = FutureProvider<int>((ref) async {
  final repository = ref.watch(transactionRepositoryProvider);
  return repository.getTodayTransactionCount();
});

/// Single transaction provider
final transactionByIdProvider =
    FutureProvider.family<TransactionEntity?, String>((ref, id) async {
  final repository = ref.watch(transactionRepositoryProvider);
  return repository.getTransactionById(id);
});
