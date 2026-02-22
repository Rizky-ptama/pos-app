import 'package:pos_app/core/database/database_service.dart';
import 'package:pos_app/data/models/transaction_item_model.dart';
import 'package:pos_app/data/models/transaction_model.dart';
import 'package:pos_app/domain/entities/transaction_entity.dart';

/// Local data source for transaction SQLite operations
class TransactionLocalDatasource {
  TransactionLocalDatasource(this._databaseService);

  final DatabaseService _databaseService;

  /// Create transaction with items in a single transaction
  Future<TransactionModel> createTransaction(TransactionModel transaction) async {
    final db = await _databaseService.database;

    await db.transaction((txn) async {
      // Insert transaction
      await txn.insert('transactions', transaction.toMap());

      // Insert transaction items
      for (final item in transaction.itemModels) {
        await txn.insert('transaction_items', item.toMap());
      }

      // Update product stock
      for (final item in transaction.items) {
        await txn.rawUpdate(
          'UPDATE products SET stock = stock - ?, updated_at = ? WHERE id = ?',
          [item.quantity, DateTime.now().toIso8601String(), item.productId],
        );
      }
    });

    return transaction;
  }

  /// Get all transactions with optional filters
  Future<List<TransactionModel>> getTransactions({
    int? limit,
    int? offset,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await _databaseService.database;

    final StringBuffer query = StringBuffer('SELECT * FROM transactions');
    final List<Object?> args = [];
    final List<String> conditions = [];

    if (startDate != null) {
      conditions.add('transaction_date >= ?');
      args.add(startDate.toIso8601String());
    }

    if (endDate != null) {
      conditions.add('transaction_date <= ?');
      args.add(endDate.toIso8601String());
    }

    if (conditions.isNotEmpty) {
      query.write(' WHERE ${conditions.join(' AND ')}');
    }

    query.write(' ORDER BY transaction_date DESC');

    if (limit != null) {
      query.write(' LIMIT ?');
      args.add(limit);
    }

    if (offset != null) {
      query.write(' OFFSET ?');
      args.add(offset);
    }

    final results = await db.rawQuery(query.toString(), args);
    return results.map((map) => TransactionModel.fromMap(map)).toList();
  }

  /// Get transaction by ID with items
  Future<TransactionModel?> getTransactionById(String id) async {
    final db = await _databaseService.database;

    final transactions = await db.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (transactions.isEmpty) return null;

    // Get items
    final items = await db.query(
      'transaction_items',
      where: 'transaction_id = ?',
      whereArgs: [id],
    );

    final itemModels = items.map((map) => TransactionItemModel.fromMap(map)).toList();

    return TransactionModel.fromMap(
      transactions.first,
      items: itemModels.map((m) => m.toEntity()).toList(),
    );
  }

  /// Get transaction by number
  Future<TransactionModel?> getTransactionByNumber(String transactionNumber) async {
    final db = await _databaseService.database;

    final transactions = await db.query(
      'transactions',
      where: 'transaction_number = ?',
      whereArgs: [transactionNumber],
      limit: 1,
    );

    if (transactions.isEmpty) return null;

    final transactionId = transactions.first['id'] as String;

    // Get items
    final items = await db.query(
      'transaction_items',
      where: 'transaction_id = ?',
      whereArgs: [transactionId],
    );

    final itemModels = items.map((map) => TransactionItemModel.fromMap(map)).toList();

    return TransactionModel.fromMap(
      transactions.first,
      items: itemModels.map((m) => m.toEntity()).toList(),
    );
  }

  /// Get today's transactions
  Future<List<TransactionModel>> getTodayTransactions() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return getTransactions(
      startDate: startOfDay,
      endDate: endOfDay,
    );
  }

  /// Get total sales for today
  Future<double> getTodaySalesTotal() async {
    final db = await _databaseService.database;
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final result = await db.rawQuery('''
      SELECT COALESCE(SUM(total_amount), 0) as total
      FROM transactions
      WHERE transaction_date >= ?
        AND transaction_date < ?
        AND payment_status = 'completed'
    ''', [startOfDay.toIso8601String(), endOfDay.toIso8601String()]);

    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }

  /// Get transaction count for today
  Future<int> getTodayTransactionCount() async {
    final db = await _databaseService.database;
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final result = await db.rawQuery('''
      SELECT COUNT(*) as count
      FROM transactions
      WHERE transaction_date >= ?
        AND transaction_date < ?
        AND payment_status = 'completed'
    ''', [startOfDay.toIso8601String(), endOfDay.toIso8601String()]);

    return (result.first['count'] as int?) ?? 0;
  }

  /// Generate next transaction number
  Future<String> generateTransactionNumber() async {
    final db = await _databaseService.database;
    final now = DateTime.now();
    final dateStr = '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final prefix = 'TRX-$dateStr-';

    // Get latest transaction number for today
    final result = await db.rawQuery('''
      SELECT transaction_number
      FROM transactions
      WHERE transaction_number LIKE ?
      ORDER BY transaction_number DESC
      LIMIT 1
    ''', ['$prefix%']);

    int nextNumber = 1;
    if (result.isNotEmpty) {
      final lastNumber = result.first['transaction_number'] as String;
      final lastSeq = int.tryParse(lastNumber.split('-').last) ?? 0;
      nextNumber = lastSeq + 1;
    }

    return '$prefix${nextNumber.toString().padLeft(4, '0')}';
  }

  /// Update product stock
  Future<void> updateProductStock(String productId, int quantitySold) async {
    final db = await _databaseService.database;
    await db.rawUpdate(
      'UPDATE products SET stock = stock - ?, updated_at = ? WHERE id = ?',
      [quantitySold, DateTime.now().toIso8601String(), productId],
    );
  }

  /// Cancel transaction (update status)
  Future<void> cancelTransaction(String id) async {
    final db = await _databaseService.database;

    // Get transaction items to restore stock
    final items = await db.query(
      'transaction_items',
      where: 'transaction_id = ?',
      whereArgs: [id],
    );

    await db.transaction((txn) async {
      // Restore stock
      for (final item in items) {
        await txn.rawUpdate(
          'UPDATE products SET stock = stock + ?, updated_at = ? WHERE id = ?',
          [
            item['quantity'],
            DateTime.now().toIso8601String(),
            item['product_id'],
          ],
        );
      }

      // Update transaction status
      await txn.update(
        'transactions',
        {
          'payment_status': PaymentStatus.cancelled.name,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }
}
