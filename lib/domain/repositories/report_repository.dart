import 'package:pos_app/domain/entities/report_entity.dart';
import 'package:pos_app/domain/entities/transaction_entity.dart';

/// Report repository interface
abstract class ReportRepository {
  /// Get sales summary for a date range
  Future<SalesSummaryEntity> getSalesSummary(DateRange dateRange);

  /// Get total sales amount for a date range
  Future<double> getTotalSales(DateRange dateRange);

  /// Get transaction count for a date range
  Future<int> getTransactionCount(DateRange dateRange);

  /// Get average transaction amount for a date range
  Future<double> getAverageTransaction(DateRange dateRange);

  /// Get best selling products for a date range
  Future<List<BestSellingProductEntity>> getBestSellingProducts(
    DateRange dateRange, {
    int limit = 5,
  });

  /// Get transaction history for a date range
  Future<List<TransactionEntity>> getTransactionHistory(
    DateRange dateRange, {
    int? limit,
    int? offset,
  });

  /// Get transaction detail by ID
  Future<TransactionEntity?> getTransactionDetail(String transactionId);
}
