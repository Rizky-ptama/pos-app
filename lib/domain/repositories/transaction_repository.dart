import 'package:pos_app/domain/entities/transaction_entity.dart';

/// Abstract repository interface for transaction operations
abstract class TransactionRepository {
  /// Create new transaction with items
  Future<TransactionEntity> createTransaction(TransactionEntity transaction);

  /// Get all transactions with optional pagination
  Future<List<TransactionEntity>> getTransactions({
    int? limit,
    int? offset,
    DateTime? startDate,
    DateTime? endDate,
  });

  /// Get transaction by ID with items
  Future<TransactionEntity?> getTransactionById(String id);

  /// Get transaction by transaction number
  Future<TransactionEntity?> getTransactionByNumber(String transactionNumber);

  /// Get today's transactions
  Future<List<TransactionEntity>> getTodayTransactions();

  /// Get total sales amount for today
  Future<double> getTodaySalesTotal();

  /// Get transaction count for today
  Future<int> getTodayTransactionCount();

  /// Generate next transaction number
  Future<String> generateTransactionNumber();

  /// Update stock after transaction
  Future<void> updateProductStock(String productId, int quantitySold);

  /// Delete transaction (soft delete or cancel)
  Future<void> cancelTransaction(String id);
}
