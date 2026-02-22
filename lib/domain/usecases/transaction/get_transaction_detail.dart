import 'package:pos_app/domain/entities/transaction_entity.dart';
import 'package:pos_app/domain/repositories/transaction_repository.dart';

/// Use case for getting transaction detail
class GetTransactionDetail {
  GetTransactionDetail(this._repository);

  final TransactionRepository _repository;

  Future<TransactionEntity?> call(String id) async {
    return _repository.getTransactionById(id);
  }

  Future<TransactionEntity?> byNumber(String transactionNumber) async {
    return _repository.getTransactionByNumber(transactionNumber);
  }
}
