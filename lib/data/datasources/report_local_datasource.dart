import 'package:pos_app/core/database/database_service.dart';
import 'package:pos_app/data/models/transaction_model.dart';
import 'package:pos_app/data/models/transaction_item_model.dart';
import 'package:pos_app/domain/entities/report_entity.dart';

/// Report local datasource for SQLite queries
class ReportLocalDatasource {
  ReportLocalDatasource(this._databaseService);

  final DatabaseService _databaseService;

  /// Get total sales for a date range
  Future<double> getTotalSales(DateRange dateRange) async {
    final db = await _databaseService.database;
    final result = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(total_amount), 0) as total
      FROM transactions
      WHERE transaction_date >= ?
        AND transaction_date <= ?
        AND payment_status = 'completed'
      ''',
      [
        dateRange.startDate.toIso8601String(),
        dateRange.endDate.toIso8601String(),
      ],
    );

    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  /// Get transaction count for a date range
  Future<int> getTransactionCount(DateRange dateRange) async {
    final db = await _databaseService.database;
    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) as count
      FROM transactions
      WHERE transaction_date >= ?
        AND transaction_date <= ?
        AND payment_status = 'completed'
      ''',
      [
        dateRange.startDate.toIso8601String(),
        dateRange.endDate.toIso8601String(),
      ],
    );

    return (result.first['count'] as int?) ?? 0;
  }

  /// Get average transaction amount for a date range
  Future<double> getAverageTransaction(DateRange dateRange) async {
    final db = await _databaseService.database;
    final result = await db.rawQuery(
      '''
      SELECT COALESCE(AVG(total_amount), 0) as average
      FROM transactions
      WHERE transaction_date >= ?
        AND transaction_date <= ?
        AND payment_status = 'completed'
      ''',
      [
        dateRange.startDate.toIso8601String(),
        dateRange.endDate.toIso8601String(),
      ],
    );

    return (result.first['average'] as num?)?.toDouble() ?? 0.0;
  }

  /// Get best selling products for a date range
  Future<List<BestSellingProductEntity>> getBestSellingProducts(
    DateRange dateRange, {
    int limit = 5,
  }) async {
    final db = await _databaseService.database;
    final result = await db.rawQuery(
      '''
      SELECT
        ti.product_id,
        ti.product_name,
        SUM(ti.quantity) as total_quantity,
        SUM(ti.subtotal) as total_revenue
      FROM transaction_items ti
      INNER JOIN transactions t ON ti.transaction_id = t.id
      WHERE t.transaction_date >= ?
        AND t.transaction_date <= ?
        AND t.payment_status = 'completed'
      GROUP BY ti.product_id, ti.product_name
      ORDER BY total_quantity DESC
      LIMIT ?
      ''',
      [
        dateRange.startDate.toIso8601String(),
        dateRange.endDate.toIso8601String(),
        limit,
      ],
    );

    return result.map((row) {
      return BestSellingProductEntity(
        productId: row['product_id'] as String,
        productName: row['product_name'] as String,
        totalQuantity: (row['total_quantity'] as num).toInt(),
        totalRevenue: (row['total_revenue'] as num).toDouble(),
      );
    }).toList();
  }

  /// Get transaction history for a date range
  Future<List<TransactionModel>> getTransactionHistory(
    DateRange dateRange, {
    int? limit,
    int? offset,
  }) async {
    final db = await _databaseService.database;

    String query = '''
      SELECT * FROM transactions
      WHERE transaction_date >= ?
        AND transaction_date <= ?
      ORDER BY transaction_date DESC
    ''';

    final params = <dynamic>[
      dateRange.startDate.toIso8601String(),
      dateRange.endDate.toIso8601String(),
    ];

    if (limit != null) {
      query += ' LIMIT ?';
      params.add(limit);
    }

    if (offset != null) {
      query += ' OFFSET ?';
      params.add(offset);
    }

    final result = await db.rawQuery(query, params);

    final transactions = <TransactionModel>[];
    for (final row in result) {
      // Get transaction items
      final itemsResult = await db.query(
        'transaction_items',
        where: 'transaction_id = ?',
        whereArgs: [row['id']],
      );

      final items = itemsResult.map((itemRow) {
        return TransactionItemModel.fromMap(itemRow);
      }).toList();

      transactions.add(TransactionModel.fromMap(row, items: items));
    }

    return transactions;
  }

  /// Get transaction detail by ID
  Future<TransactionModel?> getTransactionDetail(String transactionId) async {
    final db = await _databaseService.database;

    final result = await db.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [transactionId],
    );

    if (result.isEmpty) return null;

    // Get transaction items
    final itemsResult = await db.query(
      'transaction_items',
      where: 'transaction_id = ?',
      whereArgs: [transactionId],
    );

    final items = itemsResult.map((row) {
      return TransactionItemModel.fromMap(row);
    }).toList();

    return TransactionModel.fromMap(result.first, items: items);
  }

  /// Get sales summary for a date range
  Future<SalesSummaryEntity> getSalesSummary(DateRange dateRange) async {
    final totalSales = await getTotalSales(dateRange);
    final transactionCount = await getTransactionCount(dateRange);
    final averageTransaction = await getAverageTransaction(dateRange);
    final bestSellingProducts = await getBestSellingProducts(dateRange);

    return SalesSummaryEntity(
      totalSales: totalSales,
      transactionCount: transactionCount,
      averageTransaction: averageTransaction,
      bestSellingProducts: bestSellingProducts,
    );
  }
}
