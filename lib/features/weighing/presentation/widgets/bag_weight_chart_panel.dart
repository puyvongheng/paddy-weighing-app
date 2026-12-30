import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/weighing_controller.dart';

enum _ChartStyle { bar, line }

/// Modern, responsive chart graphics panel visualizing bag weights,
/// min/max/average stats, and interactive tooltips.
class BagWeightChartPanel extends StatefulWidget {
  const BagWeightChartPanel({
    super.key,
    required this.bags,
    this.height = 210,
  });

  final List<BagWeightEntry> bags;
  final double height;

  @override
  State<BagWeightChartPanel> createState() => _BagWeightChartPanelState();
}

class _BagWeightChartPanelState extends State<BagWeightChartPanel> {
  _ChartStyle _chartStyle = _ChartStyle.bar;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bags = widget.bags;

    if (bags.isEmpty) {
      return const SizedBox.shrink();
    }

    double sum = 0;
    BagWeightEntry minBag = bags.first;
    BagWeightEntry maxBag = bags.first;
    for (final b in bags) {
      sum += b.weightKg;
      if (b.weightKg < minBag.weightKg) minBag = b;
      if (b.weightKg > maxBag.weightKg) maxBag = b;
    }
    final avg = sum / bags.length;

    // Keep bar chart fast and readable by showing latest 24 bags if large,
    // while line chart displays the full trend (downsampled if > 80 bags).
    final barBags = bags.length > 24 ? bags.sublist(bags.length - 24) : bags;
    final lineBags = _downsampleForLine(bags, maxPoints: 80);

    final minY = math.max(0.0, (minBag.weightKg - 5).floorToDouble());
    final maxY = (maxBag.weightKg + 5).ceilToDouble();

    return Container(
      margin: const EdgeInsets.fromLTRB(10, 8, 10, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141418) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header + Chart Type Switcher
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.brandGreen.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.bar_chart_rounded,
                  size: 16,
                  color: isDark ? const Color(0xFF4ADE80) : AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'ក្រាហ្វិកទម្ងន់បាវ (${bags.length} បាវ)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
              _buildStyleToggle(isDark),
            ],
          ),
          const SizedBox(height: 8),

          // Min / Avg / Max Stat Chips
          Row(
            children: [
              Expanded(
                child: _buildStatChip(
                  label: 'មធ្យម',
                  value: '${avg.toStringAsFixed(1)} kg',
                  color: const Color(0xFF0284C7),
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildStatChip(
                  label: 'ធ្ងន់បំផុត (#${maxBag.bagNumber})',
                  value: '${maxBag.weightKg.toStringAsFixed(1)} kg',
                  color: AppColors.brandGreen,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildStatChip(
                  label: 'ស្រាលបំផុត (#${minBag.bagNumber})',
                  value: '${minBag.weightKg.toStringAsFixed(1)} kg',
                  color: const Color(0xFFD97706),
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Chart Area
          SizedBox(
            height: widget.height,
            child: _chartStyle == _ChartStyle.bar
                ? _buildBarChart(barBags, minY, maxY, isDark)
                : _buildLineChart(lineBags, minY, maxY, isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildStyleToggle(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1F1F23) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _styleBtn(
            icon: Icons.bar_chart,
            selected: _chartStyle == _ChartStyle.bar,
            isDark: isDark,
            tooltip: 'ក្រាហ្វិកសសរ',
            onTap: () => setState(() => _chartStyle = _ChartStyle.bar),
          ),
          _styleBtn(
            icon: Icons.show_chart,
            selected: _chartStyle == _ChartStyle.line,
            isDark: isDark,
            tooltip: 'ក្រាហ្វិកខ្សែ',
            onTap: () => setState(() => _chartStyle = _ChartStyle.line),
          ),
        ],
      ),
    );
  }

  Widget _styleBtn({
    required IconData icon,
    required bool selected,
    required bool isDark,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: selected
                ? (isDark ? AppColors.brandGreen : AppColors.primary)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            icon,
            size: 16,
            color: selected
                ? Colors.white
                : (isDark ? Colors.grey.shade400 : AppColors.textSecondary),
          ),
        ),
      ),
    );
  }

  Widget _buildStatChip({
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: isDark ? Colors.grey.shade300 : AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 1),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart(List<BagWeightEntry> bags, double minY, double maxY, bool isDark) {
    final barColor = isDark ? const Color(0xFF4ADE80) : AppColors.primary;
    final labelInterval = bags.length <= 8 ? 1 : (bags.length / 6).ceil();

    return BarChart(
      BarChartData(
        minY: minY,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0),
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
        ),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => isDark ? const Color(0xFF27272A) : const Color(0xFF1E293B),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final bag = bags[groupIndex];
              return BarTooltipItem(
                '#${bag.bagNumber}\n${bag.weightKg.toStringAsFixed(1)} kg',
                const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 34,
              getTitlesWidget: (value, meta) => Text(
                value.toInt().toString(),
                style: TextStyle(
                  fontSize: 10,
                  color: isDark ? Colors.grey.shade400 : AppColors.textSecondary,
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= bags.length || idx % labelInterval != 0) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '#${bags[idx].bagNumber}',
                    style: TextStyle(
                      fontSize: 9,
                      color: isDark ? Colors.grey.shade400 : AppColors.textSecondary,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(bags.length, (i) {
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: bags[i].weightKg,
                width: bags.length <= 10 ? 16 : (bags.length <= 16 ? 10 : 7),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    barColor.withValues(alpha: 0.7),
                    barColor,
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildLineChart(List<BagWeightEntry> bags, double minY, double maxY, bool isDark) {
    final lineColor = isDark ? const Color(0xFF4ADE80) : AppColors.primary;
    final labelInterval = bags.length <= 8 ? 1 : (bags.length / 6).ceil();

    return LineChart(
      LineChartData(
        minY: minY,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0),
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => isDark ? const Color(0xFF27272A) : const Color(0xFF1E293B),
            getTooltipItems: (spots) => spots.map((spot) {
              final bag = bags[spot.x.toInt()];
              return LineTooltipItem(
                '#${bag.bagNumber}: ${bag.weightKg.toStringAsFixed(1)} kg',
                const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
              );
            }).toList(),
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 34,
              getTitlesWidget: (value, meta) => Text(
                value.toInt().toString(),
                style: TextStyle(
                  fontSize: 10,
                  color: isDark ? Colors.grey.shade400 : AppColors.textSecondary,
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= bags.length || idx % labelInterval != 0) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '#${bags[idx].bagNumber}',
                    style: TextStyle(
                      fontSize: 9,
                      color: isDark ? Colors.grey.shade400 : AppColors.textSecondary,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: List.generate(
              bags.length,
              (i) => FlSpot(i.toDouble(), bags[i].weightKg),
            ),
            isCurved: true,
            preventCurveOverShooting: true,
            color: lineColor,
            barWidth: 2.5,
            dotData: FlDotData(show: bags.length <= 25),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  lineColor.withValues(alpha: 0.28),
                  lineColor.withValues(alpha: 0.02),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<BagWeightEntry> _downsampleForLine(List<BagWeightEntry> bags, {required int maxPoints}) {
    if (bags.length <= maxPoints) return bags;
    final step = bags.length / maxPoints;
    final sampled = <BagWeightEntry>[];
    for (int i = 0; i < maxPoints - 1; i++) {
      sampled.add(bags[(i * step).floor()]);
    }
    sampled.add(bags.last);
    return sampled;
  }
}
