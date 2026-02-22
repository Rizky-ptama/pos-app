import 'package:pos_app/domain/entities/report_entity.dart';
import 'package:pos_app/domain/repositories/report_repository.dart';

/// Use case to get sales summary for a date range
class GetSalesSummary {
  GetSalesSummary(this._repository);

  final ReportRepository _repository;

  Future<SalesSummaryEntity> call(DateRange dateRange) {
    return _repository.getSalesSummary(dateRange);
  }
}
