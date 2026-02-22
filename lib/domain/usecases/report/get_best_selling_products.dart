import 'package:pos_app/domain/entities/report_entity.dart';
import 'package:pos_app/domain/repositories/report_repository.dart';

/// Use case to get best selling products for a date range
class GetBestSellingProducts {
  GetBestSellingProducts(this._repository);

  final ReportRepository _repository;

  Future<List<BestSellingProductEntity>> call(
    DateRange dateRange, {
    int limit = 5,
  }) {
    return _repository.getBestSellingProducts(dateRange, limit: limit);
  }
}
