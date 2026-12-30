import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../settings/domain/currency_settings_provider.dart';
import '../../domain/weighing_controller.dart';

/// Calculation summary widget matching the screenshot with rice sack illustration
/// and key financial/weight metrics.
class CalculationSummaryCard extends ConsumerStatefulWidget {
  const CalculationSummaryCard({
    super.key,
    required this.calculation,
    required this.onDeductionChanged,
    required this.onChargesChanged,
    required this.onDiscountChanged,
    required this.onPaidChanged,
  });

  final WeighingCalculation calculation;
  final void Function(double kg, double percent, bool isPercent) onDeductionChanged;
  final void Function(int charges) onChargesChanged;
  final void Function(int discount) onDiscountChanged;
  final void Function(int paid) onPaidChanged;

  @override
  ConsumerState<CalculationSummaryCard> createState() => _CalculationSummaryCardState();
}

class _CalculationSummaryCardState extends ConsumerState<CalculationSummaryCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currencySettings = ref.watch(currencySettingsProvider);
    final calc = widget.calculation;
    final avgWeight = calc.totalBags > 0
        ? (calc.grossWeight / calc.totalBags).toStringAsFixed(1)
        : '0.0';

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : const Color(0xFFFEFDF9),
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.secondary.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Illustration / Icon on Left
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF18181B) : AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      AppAssets.riceBag,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(
                          Icons.grass,
                          size: 48,
                          color: AppColors.secondaryDark,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Metrics on Right matching screenshot
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Total Bags (ចំនួនបាវ)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'ចំនួនបាវ',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            '${calc.totalBags} បាវ',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),

                      // Total Weight (ទម្ងន់សរុប)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'ទម្ងន់សរុប',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            '${calc.grossWeight.toStringAsFixed(1)} kg',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),

                      // Average/Bag (មធ្យម/បាវ)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'មធ្យម/បាវ',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            '$avgWeight kg',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.secondaryDark,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 12),

                      // Total Amount (ប្រាក់សរុប)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'ប្រាក់សរុប',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            currencySettings.formatKhrAmount(calc.finalAmount),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Expand / Collapse Details Button
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
              color: AppColors.surfaceVariant.withValues(alpha: 0.5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _isExpanded ? 'លាក់ព័ត៌មានលម្អិត' : 'ព័ត៌មានលម្អិតបន្ថែម (កាត់កង, បង់ប្រាក់)',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Icon(
                    _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),

          // Collapsible Detailed Adjustment Fields
          if (_isExpanded) ...[
            Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                children: [
                  _buildDetailRow(
                    label: 'ទម្ងន់សុទ្ធ',
                    value: '${calc.netWeight.toStringAsFixed(1)} kg',
                  ),
                  _buildDetailRow(
                    label: 'តម្លៃក្នុង 1 kg',
                    value: currencySettings.formatKhrAmount(calc.pricePerKg),
                  ),
                  _buildDetailRow(
                    label: 'ការបន្ថែម (+)',
                    value: currencySettings.formatKhrAmount(calc.additionalCharges),
                  ),
                  _buildDetailRow(
                    label: 'បញ្ចុះតម្លៃ (-)',
                    value: currencySettings.formatKhrAmount(calc.discount),
                  ),
                  _buildDetailRow(
                    label: 'ប្រាក់បានបង់',
                    value: currencySettings.formatKhrAmount(calc.amountPaid),
                    valueColor: AppColors.primary,
                  ),
                  _buildDetailRow(
                    label: 'ប្រាក់នៅសល់',
                    value: currencySettings.formatKhrAmount(calc.remaining),
                    valueColor: calc.remaining > 0 ? AppColors.error : AppColors.primary,
                    isBold: true,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required String label,
    required String value,
    Color? valueColor,
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

