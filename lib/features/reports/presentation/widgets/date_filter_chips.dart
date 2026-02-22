import 'package:flutter/material.dart';
import 'package:pos_app/domain/entities/report_entity.dart';

/// Date filter chips for selecting date range
class DateFilterChips extends StatelessWidget {
  const DateFilterChips({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
    this.onCustomDatePressed,
    this.customDateRange,
  });

  final DateRangeFilter selectedFilter;
  final ValueChanged<DateRangeFilter> onFilterChanged;
  final VoidCallback? onCustomDatePressed;
  final DateRange? customDateRange;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: DateRangeFilter.values.map((filter) {
          final isSelected = filter == selectedFilter;

          if (filter == DateRangeFilter.custom) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _CustomDateChip(
                isSelected: isSelected,
                customDateRange: customDateRange,
                onPressed: onCustomDatePressed ?? () {},
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(filter.displayName),
              selected: isSelected,
              onSelected: (_) => onFilterChanged(filter),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Custom date chip with date range display
class _CustomDateChip extends StatelessWidget {
  const _CustomDateChip({
    required this.isSelected,
    required this.onPressed,
    this.customDateRange,
  });

  final bool isSelected;
  final VoidCallback onPressed;
  final DateRange? customDateRange;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    String label = 'Pilih Tanggal';
    if (isSelected && customDateRange != null) {
      label = customDateRange!.formattedRange;
    }

    return FilterChip(
      avatar: Icon(
        Icons.calendar_today,
        size: 16,
        color: isSelected ? colorScheme.onSecondaryContainer : colorScheme.onSurfaceVariant,
      ),
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onPressed(),
    );
  }
}
