import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos_app/core/constants/app_constants.dart';
import 'package:pos_app/core/theme/color_system.dart';
import 'package:pos_app/domain/entities/report_entity.dart';
import 'package:pos_app/features/reports/presentation/providers/report_provider.dart';
import 'package:pos_app/features/reports/presentation/widgets/best_selling_card.dart';
import 'package:pos_app/features/reports/presentation/widgets/date_filter_chips.dart';
import 'package:pos_app/features/reports/presentation/widgets/summary_card.dart';
import 'package:pos_app/features/reports/presentation/widgets/transaction_history_card.dart';

class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadReport();
    });
  }

  void _loadReport() {
    final dateRange = ref.read(activeDateRangeProvider);
    ref.read(reportControllerProvider.notifier).loadReport(dateRange);
  }

  Future<void> _showCustomDatePicker() async {
    final now = DateTime.now();
    final initialRange = ref.read(customDateRangeProvider) ?? DateRange.today();

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: now,
      initialDateRange: DateTimeRange(
        start: initialRange.startDate,
        end: initialRange.endDate,
      ),
      helpText: 'Pilih Rentang Tanggal',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      saveText: 'Pilih',
    );

    if (picked != null) {
      final customRange = DateRange(
        startDate: picked.start,
        endDate: DateTime(
          picked.end.year,
          picked.end.month,
          picked.end.day,
          23,
          59,
          59,
        ),
      );
      ref.read(customDateRangeProvider.notifier).state = customRange;
      ref.read(dateRangeFilterProvider.notifier).state = DateRangeFilter.custom;
      _loadReport();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final selectedFilter = ref.watch(dateRangeFilterProvider);
    final customDateRange = ref.watch(customDateRangeProvider);
    final reportState = ref.watch(reportControllerProvider);

    // Listen for filter changes
    ref.listen(dateRangeFilterProvider, (previous, next) {
      if (previous != next && next != DateRangeFilter.custom) {
        _loadReport();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _loadReport();
        },
        child: CustomScrollView(
          slivers: [
            // Date filter chips
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 8),
                child: DateFilterChips(
                  selectedFilter: selectedFilter,
                  customDateRange: customDateRange,
                  onFilterChanged: (filter) {
                    ref.read(dateRangeFilterProvider.notifier).state = filter;
                  },
                  onCustomDatePressed: _showCustomDatePicker,
                ),
              ),
            ),

            // Content
            if (reportState.isLoading && reportState.summary == null)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (reportState.hasError)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: colorScheme.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        reportState.errorMessage ?? 'Terjadi kesalahan',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _loadReport,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              // Summary cards
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ringkasan',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: SummaryCard(
                              title: 'Total Penjualan',
                              value: reportState.summary?.formattedTotalSales ?? 'Rp 0',
                              icon: Icons.attach_money,
                              iconColor: AppColors.success,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SummaryCard(
                              title: 'Transaksi',
                              value: '${reportState.summary?.transactionCount ?? 0}',
                              icon: Icons.receipt_long,
                              iconColor: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SummaryCardCompact(
                        title: 'Rata-rata Transaksi',
                        value: reportState.summary?.formattedAverageTransaction ?? 'Rp 0',
                        icon: Icons.analytics,
                        iconColor: AppColors.secondary,
                      ),
                    ],
                  ),
                ),
              ),

              // Best selling products
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: BestSellingCard(
                    products: reportState.summary?.bestSellingProducts ?? [],
                  ),
                ),
              ),

              // Transaction history header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Riwayat Transaksi',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${reportState.transactions.length} transaksi',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Transaction list
              if (reportState.transactions.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 64,
                            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Belum ada transaksi',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Transaksi akan muncul di sini',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final transaction = reportState.transactions[index];
                      return TransactionHistoryCard(
                        transaction: transaction,
                        onTap: () {
                          context.push('/transactions/${transaction.id}');
                        },
                      );
                    },
                    childCount: reportState.transactions.length,
                  ),
                ),

              // Bottom padding
              const SliverToBoxAdapter(
                child: SizedBox(height: 16),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
