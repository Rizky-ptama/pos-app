/// Sales summary entity for report dashboard
class SalesSummaryEntity {
  const SalesSummaryEntity({
    required this.totalSales,
    required this.transactionCount,
    required this.averageTransaction,
    this.bestSellingProducts = const [],
  });

  final double totalSales;
  final int transactionCount;
  final double averageTransaction;
  final List<BestSellingProductEntity> bestSellingProducts;

  /// Get formatted total sales
  String get formattedTotalSales => 'Rp ${_formatNumber(totalSales.toInt())}';

  /// Get formatted average transaction
  String get formattedAverageTransaction =>
      'Rp ${_formatNumber(averageTransaction.toInt())}';

  /// Format number with thousand separator
  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  SalesSummaryEntity copyWith({
    double? totalSales,
    int? transactionCount,
    double? averageTransaction,
    List<BestSellingProductEntity>? bestSellingProducts,
  }) {
    return SalesSummaryEntity(
      totalSales: totalSales ?? this.totalSales,
      transactionCount: transactionCount ?? this.transactionCount,
      averageTransaction: averageTransaction ?? this.averageTransaction,
      bestSellingProducts: bestSellingProducts ?? this.bestSellingProducts,
    );
  }
}

/// Best selling product entity
class BestSellingProductEntity {
  const BestSellingProductEntity({
    required this.productId,
    required this.productName,
    required this.totalQuantity,
    required this.totalRevenue,
  });

  final String productId;
  final String productName;
  final int totalQuantity;
  final double totalRevenue;

  /// Get formatted total revenue
  String get formattedTotalRevenue => 'Rp ${_formatNumber(totalRevenue.toInt())}';

  /// Format number with thousand separator
  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }
}

/// Date range filter enum
enum DateRangeFilter {
  today,
  thisWeek,
  thisMonth,
  custom;

  String get displayName {
    switch (this) {
      case DateRangeFilter.today:
        return 'Hari Ini';
      case DateRangeFilter.thisWeek:
        return 'Minggu Ini';
      case DateRangeFilter.thisMonth:
        return 'Bulan Ini';
      case DateRangeFilter.custom:
        return 'Pilih Tanggal';
    }
  }
}

/// Date range for custom filter
class DateRange {
  const DateRange({
    required this.startDate,
    required this.endDate,
  });

  final DateTime startDate;
  final DateTime endDate;

  /// Get formatted date range string
  String get formattedRange {
    final start = '${startDate.day}/${startDate.month}/${startDate.year}';
    final end = '${endDate.day}/${endDate.month}/${endDate.year}';
    return '$start - $end';
  }

  /// Create date range for today
  factory DateRange.today() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return DateRange(startDate: startOfDay, endDate: endOfDay);
  }

  /// Create date range for this week
  factory DateRange.thisWeek() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startDate = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    final endDate = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return DateRange(startDate: startDate, endDate: endDate);
  }

  /// Create date range for this month
  factory DateRange.thisMonth() {
    final now = DateTime.now();
    final startDate = DateTime(now.year, now.month, 1);
    final endDate = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return DateRange(startDate: startDate, endDate: endDate);
  }

  /// Create from filter type
  factory DateRange.fromFilter(DateRangeFilter filter) {
    switch (filter) {
      case DateRangeFilter.today:
        return DateRange.today();
      case DateRangeFilter.thisWeek:
        return DateRange.thisWeek();
      case DateRangeFilter.thisMonth:
        return DateRange.thisMonth();
      case DateRangeFilter.custom:
        return DateRange.today(); // Default to today for custom
    }
  }
}
