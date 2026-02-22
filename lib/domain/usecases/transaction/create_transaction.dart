import 'package:pos_app/domain/entities/transaction_entity.dart';
import 'package:pos_app/domain/repositories/transaction_repository.dart';

/// Use case for creating a new transaction
class CreateTransaction {
  CreateTransaction(this._repository);

  final TransactionRepository _repository;

  Future<TransactionEntity> call(TransactionEntity transaction) async {
    return _repository.createTransaction(transaction);
  }
}
