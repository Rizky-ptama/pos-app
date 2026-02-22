import 'package:pos_app/data/datasources/transaction_local_datasource.dart';
import 'package:pos_app/data/models/transaction_model.dart';
import 'package:pos_app/domain/entities/transaction_entity.dart';
import 'package:pos_app/domain/repositories/transaction_repository.dart';

/// Implementation of TransactionRepository using local SQLite datasource
class TransactionRepositoryImpl implements TransactionRepository {
  TransactionRepositoryImpl(this._localDatasource);

  final TransactionLocalDatasource _localDatasource;

  @override
  Future<TransactionEntity> createTransaction(TransactionEntity transaction) async {
    final model = TransactionModel.fromEntity(transaction);
    final result = await _localDatasource.createTransaction(model);
    return result.toEntity();
  }

  @override
  Future<List<TransactionEntity>> getTransactions({
    int? limit,
    int? offset,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final transactions = await _localDatasource.getTransactions(
      limit: limit,
      offset: offset,
      startDate: startDate,
      endDate: endDate,
    );
    return transactions.map((model) => model.toEntity()).toList();
  }

  @override
  Future<TransactionEntity?> getTransactionById(String id) async {
    final transaction = await _localDatasource.getTransactionById(id);
    return transaction?.toEntity();
  }

  @override
  Future<TransactionEntity?> getTransactionByNumber(String transactionNumber) async {
    final transaction = await _localDatasource.getTransactionByNumber(transactionNumber);
    return transaction?.toEntity();
  }

  @override
  Future<List<TransactionEntity>> getTodayTransactions() async {
    final transactions = await _localDatasource.getTodayTransactions();
    return transactions.map((model) => model.toEntity()).toList();
  }

  @override
  Future<double> getTodaySalesTotal() async {
    return _localDatasource.getTodaySalesTotal();
  }

  @override
  Future<int> getTodayTransactionCount() async {
    return _localDatasource.getTodayTransactionCount();
  }

  @override
  Future<String> generateTransactionNumber() async {
    return _localDatasource.generateTransactionNumber();
  }

  @override
  Future<void> updateProductStock(String productId, int quantitySold) async {
    await _localDatasource.updateProductStock(productId, quantitySold);
  }

  @override
  Future<void> cancelTransaction(String id) async {
    await _localDatasource.cancelTransaction(id);
  }
}
