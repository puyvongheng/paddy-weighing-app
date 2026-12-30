import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/summary_card.dart';
import '../../domain/report_providers.dart';

/// Reports screen showing summary metrics, trends, and charts for selected period.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  int _selectedFilterIndex = 2; // 0: Today, 1: This Week, 2: This Month, 3: Custom

  void _onFilterChanged(int index) async {
    setState(() => _selectedFilterIndex = index);
    final now = DateTime.now();

    DateTime start;
    DateTime end = now;

    switch (index) {
      case 0: // Today
        start = DateTime(now.year, now.month, now.day);
        break;
      case 1: // This Week
        start = now.subtract(Duration(days: now.weekday - 1));
        start = DateTime(start.year, start.month, start.day);
        break;
      case 2: // This Month
        start = DateTime(now.year, now.month, 1);
        break;
      case 3: // Custom
        final picked = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2020),
          lastDate: DateTime(2035),
          initialDateRange: ref.read(selectedDateRangeProvider),
        );
        if (picked != null) {
          ref.read(selectedDateRangeProvider.notifier).state = picked;
        }
        return;
      default:
        start = DateTime(now.year, now.month, 1);
    }

    ref.read(selectedDateRangeProvider.notifier).state = DateTimeRange(start: start, end: end);
  }

  @override
  Widget build(BuildContext context) {
    final summaryAsync = ref.watch(reportSummaryProvider);
    final trendsAsync = ref.watch(dailyTrendsProvider);
    final distributionAsync = ref.watch(riceTypeDistributionProvider);
    final dateRange = ref.watch(selectedDateRangeProvider);

    final rangeText = '${DateFormat('dd/MM/yyyy').format(dateRange.start)} - ${DateFormat('dd/MM/yyyy').format(dateRange.end)}';

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(
        title: const Text('របាយការណ៍', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Period Filter Buttons
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildPeriodChip(0, 'ថ្ងៃនេះ', isDark),
                  const SizedBox(width: 8),
                  _buildPeriodChip(1, 'សប្តាហ៍នេះ', isDark),
                  const SizedBox(width: 8),
                  _buildPeriodChip(2, 'ខែនេះ', isDark),
                  const SizedBox(width: 8),
                  _buildPeriodChip(3, 'កំណត់ខ្លួនឯង', isDark),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'កាលបរិច្ឆេទ: $rangeText',
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),

            // Summary Metrics Grid
            summaryAsync.when(
              data: (summary) => Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SummaryCard(
                          icon: Icons.assignment_outlined,
                          title: 'ចំនួនប្រតិបត្តិការ',
                          value: '${summary.totalSessions}',
                          unit: 'លើក',
                          gradient: AppColors.cardGreenGradient,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SummaryCard(
                          imageAsset: AppAssets.riceBag,
                          title: 'ចំនួនបាវសរុប',
                          value: '${summary.totalBags}',
                          unit: 'បាវ',
                          gradient: AppColors.cardMonochromeGradient,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SummaryCard(
                          imageAsset: AppAssets.scale,
                          title: 'ទម្ងន់សរុប',
                          value: summary.totalWeightKg.toStringAsFixed(0),
                          unit: 'kg',
                          gradient: AppColors.cardMonochromeGradient,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SummaryCard(
                          icon: Icons.monetization_on_outlined,
                          title: 'ប្រាក់សរុប',
                          value: CurrencyFormatter.formatKhr(summary.totalRevenueKhr),
                          unit: '',
                          gradient: AppColors.cardGreenGradient,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Financial Status Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : Colors.white,
                      borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
                      border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildMiniStat('ប្រាក់បានបង់', CurrencyFormatter.formatKhr(summary.totalPaidKhr), AppColors.primary),
                        const VerticalDivider(width: 20),
                        _buildMiniStat(
                          'ប្រាក់នៅសល់',
                          CurrencyFormatter.formatKhr(summary.totalOutstandingKhr),
                          summary.totalOutstandingKhr > 0 ? AppColors.error : AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
            ),
            const SizedBox(height: 20),

            // Daily Trends Chart
            Text(
              'និន្នាការទម្ងន់ស្រូវ (kg)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Container(
              height: 200,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
              ),
              child: trendsAsync.when(
                data: (trends) {
                  if (trends.isEmpty) {
                    return Center(
                      child: Text('មិនមានទិន្នន័យសម្រាប់គូរក្រាហ្វិកទេ', style: TextStyle(color: isDark ? Colors.white60 : AppColors.textSecondary)),
                    );
                  }

                  return BarChart(
                    BarChartData(
                      barGroups: trends.asMap().entries.map((e) {
                        return BarChartGroupData(
                          x: e.key,
                          barRods: [
                            BarChartRodData(
                              toY: e.value.totalWeightKg,
                              color: AppColors.primary,
                              width: 14,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ],
                        );
                      }).toList(),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (val, meta) {
                              final idx = val.toInt();
                              if (idx >= 0 && idx < trends.length) {
                                return Text(
                                  DateFormat('dd/MM').format(trends[idx].date),
                                  style: TextStyle(fontSize: 10, color: isDark ? Colors.white70 : AppColors.textSecondary),
                                );
                              }
                              return const SizedBox();
                            },
                          ),
                        ),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: false),
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
              ),
            ),
            const SizedBox(height: 20),

            // Rice Type Distribution
            Text(
              'ការបែងចែកតាមប្រភេទស្រូវ (%)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
              ),
              child: distributionAsync.when(
                data: (dist) {
                  if (dist.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Text('មិនមានទិន្នន័យ', style: TextStyle(color: isDark ? Colors.white60 : AppColors.textSecondary)),
                      ),
                    );
                  }

                  return Column(
                    children: dist.map((d) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: Row(
                          children: [
                            const Icon(Icons.grass, color: AppColors.primary, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                d.riceTypeName,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ),
                            Text(
                              '${d.totalWeightKg.toStringAsFixed(0)} kg (${d.percentage.toStringAsFixed(1)}%)',
                              style: TextStyle(fontWeight: FontWeight.w600, color: isDark ? AppColors.brandGreen : AppColors.secondaryDark),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodChip(int index, String label, bool isDark) {
    final isSelected = _selectedFilterIndex == index;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => _onFilterChanged(index),
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : (isDark ? Colors.white70 : AppColors.textPrimary),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 13,
      ),
      backgroundColor: isDark ? const Color(0xFF18181B) : AppColors.surfaceVariant,
      side: BorderSide(color: isSelected ? AppColors.primary : (isDark ? AppColors.darkBorder : AppColors.border)),
    );
  }

  Widget _buildMiniStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}

