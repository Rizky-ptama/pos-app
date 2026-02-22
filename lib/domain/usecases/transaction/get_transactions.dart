import 'package:pos_app/domain/entities/transaction_entity.dart';
import 'package:pos_app/domain/repositories/transaction_repository.dart';

/// Use case for getting transactions
class GetTransactions {
  GetTransactions(this._repository);

  final TransactionRepository _repository;

  Future<List<TransactionEntity>> call({
    int? limit,
    int? offset,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return _repository.getTransactions(
      limit: limit,
      offset: offset,
      startDate: startDate,
      endDate: endDate,
    );
  }

  Future<List<TransactionEntity>> today() async {
    return _repository.getTodayTransactions();
  }
}
