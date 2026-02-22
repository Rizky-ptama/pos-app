import 'package:pos_app/domain/entities/report_entity.dart';
import 'package:pos_app/domain/entities/transaction_entity.dart';
import 'package:pos_app/domain/repositories/report_repository.dart';

/// Use case to get transaction history for a date range
class GetTransactionHistory {
  GetTransactionHistory(this._repository);

  final ReportRepository _repository;

  Future<List<TransactionEntity>> call(
    DateRange dateRange, {
    int? limit,
    int? offset,
  }) {
    return _repository.getTransactionHistory(
      dateRange,
      limit: limit,
      offset: offset,
    );
  }
}
