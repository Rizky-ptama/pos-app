import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_app/core/database/database_service.dart';
import 'package:pos_app/data/datasources/report_local_datasource.dart';
import 'package:pos_app/data/repositories/report_repository_impl.dart';
import 'package:pos_app/domain/entities/report_entity.dart';
import 'package:pos_app/domain/entities/transaction_entity.dart';
import 'package:pos_app/domain/repositories/report_repository.dart';

/// Report local datasource provider
final reportLocalDatasourceProvider = Provider<ReportLocalDatasource>((ref) {
  final databaseService = DatabaseService();
  return ReportLocalDatasource(databaseService);
});

/// Report repository provider
final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  final datasource = ref.watch(reportLocalDatasourceProvider);
  return ReportRepositoryImpl(datasource);
});

/// Current date range filter provider
final dateRangeFilterProvider =
    StateProvider<DateRangeFilter>((ref) => DateRangeFilter.today);

/// Custom date range provider (for custom filter)
final customDateRangeProvider = StateProvider<DateRange?>((ref) => null);

/// Active date range provider (computed based on filter)
final activeDateRangeProvider = Provider<DateRange>((ref) {
  final filter = ref.watch(dateRangeFilterProvider);
  final customRange = ref.watch(customDateRangeProvider);

  if (filter == DateRangeFilter.custom && customRange != null) {
    return customRange;
  }

  return DateRange.fromFilter(filter);
});

/// Report state
enum ReportStatus {
  initial,
  loading,
  loaded,
  error,
}

class ReportState {
  const ReportState({
    this.status = ReportStatus.initial,
    this.summary,
    this.transactions = const [],
    this.errorMessage,
  });

  final ReportStatus status;
  final SalesSummaryEntity? summary;
  final List<TransactionEntity> transactions;
  final String? errorMessage;

  bool get isLoading => status == ReportStatus.loading;
  bool get hasError => status == ReportStatus.error;
  bool get isLoaded => status == ReportStatus.loaded;

  ReportState copyWith({
    ReportStatus? status,
    SalesSummaryEntity? summary,
    List<TransactionEntity>? transactions,
    String? errorMessage,
  }) {
    return ReportState(
      status: status ?? this.status,
      summary: summary ?? this.summary,
      transactions: transactions ?? this.transactions,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

/// Report controller
class ReportController extends StateNotifier<ReportState> {
  ReportController(this._repository) : super(const ReportState());

  final ReportRepository _repository;

  /// Load report data for a date range
  Future<void> loadReport(DateRange dateRange) async {
    state = state.copyWith(status: ReportStatus.loading);

    try {
      final summary = await _repository.getSalesSummary(dateRange);
      final transactions = await _repository.getTransactionHistory(dateRange);

      state = state.copyWith(
        status: ReportStatus.loaded,
        summary: summary,
        transactions: transactions,
      );
    } catch (e) {
      state = state.copyWith(
        status: ReportStatus.error,
        errorMessage: 'Gagal memuat laporan: ${e.toString()}',
      );
    }
  }

  /// Refresh report
  Future<void> refresh(DateRange dateRange) async {
    await loadReport(dateRange);
  }
}

/// Report controller provider
final reportControllerProvider =
    StateNotifierProvider<ReportController, ReportState>((ref) {
  final repository = ref.watch(reportRepositoryProvider);
  return ReportController(repository);
});

/// Sales summary provider (for quick access)
final salesSummaryProvider = FutureProvider.family<SalesSummaryEntity, DateRange>(
  (ref, dateRange) async {
    final repository = ref.watch(reportRepositoryProvider);
    return repository.getSalesSummary(dateRange);
  },
);

/// Transaction history provider (for quick access)
final transactionHistoryProvider =
    FutureProvider.family<List<TransactionEntity>, DateRange>(
  (ref, dateRange) async {
    final repository = ref.watch(reportRepositoryProvider);
    return repository.getTransactionHistory(dateRange);
  },
);

/// Best selling products provider
final bestSellingProductsProvider =
    FutureProvider.family<List<BestSellingProductEntity>, DateRange>(
  (ref, dateRange) async {
    final repository = ref.watch(reportRepositoryProvider);
    return repository.getBestSellingProducts(dateRange, limit: 5);
  },
);

/// Transaction detail provider
final transactionDetailProvider =
    FutureProvider.family<TransactionEntity?, String>(
  (ref, transactionId) async {
    final repository = ref.watch(reportRepositoryProvider);
    return repository.getTransactionDetail(transactionId);
  },
);
