import 'package:pos_app/data/datasources/report_local_datasource.dart';
import 'package:pos_app/domain/entities/report_entity.dart';
import 'package:pos_app/domain/entities/transaction_entity.dart';
import 'package:pos_app/domain/repositories/report_repository.dart';

/// Report repository implementation
class ReportRepositoryImpl implements ReportRepository {
  ReportRepositoryImpl(this._datasource);

  final ReportLocalDatasource _datasource;

  @override
  Future<SalesSummaryEntity> getSalesSummary(DateRange dateRange) {
    return _datasource.getSalesSummary(dateRange);
  }

  @override
  Future<double> getTotalSales(DateRange dateRange) {
    return _datasource.getTotalSales(dateRange);
  }

  @override
  Future<int> getTransactionCount(DateRange dateRange) {
    return _datasource.getTransactionCount(dateRange);
  }

  @override
  Future<double> getAverageTransaction(DateRange dateRange) {
    return _datasource.getAverageTransaction(dateRange);
  }

  @override
  Future<List<BestSellingProductEntity>> getBestSellingProducts(
    DateRange dateRange, {
    int limit = 5,
  }) {
    return _datasource.getBestSellingProducts(dateRange, limit: limit);
  }

  @override
  Future<List<TransactionEntity>> getTransactionHistory(
    DateRange dateRange, {
    int? limit,
    int? offset,
  }) async {
    final models = await _datasource.getTransactionHistory(
      dateRange,
      limit: limit,
      offset: offset,
    );
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<TransactionEntity?> getTransactionDetail(String transactionId) async {
    final model = await _datasource.getTransactionDetail(transactionId);
    return model?.toEntity();
  }
}
