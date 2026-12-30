import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/widgets/app_small_icon.dart';
import '../../domain/weighing_controller.dart';

/// Field by which the bag weight table can be sorted.
enum BagSortField { bagNumber, weight }

/// Live table showing entered bag weights with alternating rows, exact timestamps, and edit/delete actions.
class BagWeightTable extends StatelessWidget {
  const BagWeightTable({
    super.key,
    required this.bags,
    required this.onEditBag,
    required this.onDeleteBag,
    this.maxHeight = 320,
    this.isExpanded = false,
    this.isFullScreen = false,
    this.sortField = BagSortField.bagNumber,
    this.isDescending = false,
    this.onSortToggle,
    this.onSortWeightToggle,
  });

  final List<BagWeightEntry> bags;
  final void Function(int index, double currentWeight) onEditBag;
  final void Function(int index) onDeleteBag;
  final double maxHeight;
  final bool isExpanded;
  final bool isFullScreen;
  final BagSortField sortField;
  final bool isDescending;
  final VoidCallback? onSortToggle;
  final VoidCallback? onSortWeightToggle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (bags.isEmpty) {
      return Container(
        width: double.infinity,
        height: isFullScreen ? null : 180,
        decoration: isFullScreen
            ? BoxDecoration(
                color: isDark ? const Color(0xFF141416) : Colors.white,
              )
            : BoxDecoration(
                color: isDark ? const Color(0xFF141416) : Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
                border: Border.all(color: isDark ? const Color(0xFF28282A) : AppColors.border),
              ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppSmallIcon(
                assetPath: AppAssets.scale,
                size: 48,
                fallbackIcon: Icons.scale,
              ),
              const SizedBox(height: 8),
              Text(
                'មិនទាន់មានទិន្នន័យថ្លឹងនៅឡើយទេ',
                style: TextStyle(
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'សូមបញ្ចូលទម្ងន់បាវ រួចចុច "បញ្ចូល"',
                style: TextStyle(
                  color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final listView = ListView.separated(
      shrinkWrap: !isExpanded,
      itemCount: bags.length,
      separatorBuilder: (_, __) => Divider(
        height: 1,
        thickness: 1,
        color: isDark ? const Color(0xFF28282A) : AppColors.border,
      ),
      itemBuilder: (context, index) {
        final bag = bags[index];
        final isEven = index % 2 == 0;
        final timeFormatted = DateFormat('HH:mm:ss').format(bag.createdAt);

        return Container(
          color: isEven
              ? (isDark ? const Color(0xFF161618) : Colors.white)
              : (isDark ? const Color(0xFF0D0D0E) : AppColors.surfaceVariant.withValues(alpha: 0.5)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              // Bag Number (ល.រ)
              SizedBox(
                width: 60,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '#${bag.bagNumber}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isDark ? const Color(0xFF4ADE80) : AppColors.textPrimary,
                    ),
                  ),
                ),
              ),

              // Weight (kg)
              Expanded(
                child: Text(
                  '${bag.weightKg.toStringAsFixed(1)} kg',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),

              // Timestamp (ម៉ោងកត់)
              SizedBox(
                width: 85,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      timeFormatted,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7),
                      ),
                    ),
                  ],
                ),
              ),

              // Action buttons: Edit & Delete
              SizedBox(
                width: 85,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      onTap: () => onEditBag(index, bag.weightKg),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: isDark ? AppColors.brandGreen : AppColors.primaryDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => onDeleteBag(index),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: isDark ? const Color(0xFFF87171) : AppColors.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );

    return Container(
      width: double.infinity,
      decoration: isFullScreen
          ? BoxDecoration(
              color: isDark ? const Color(0xFF141416) : Colors.white,
            )
          : BoxDecoration(
              color: isDark ? const Color(0xFF141416) : Colors.white,
              borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
              border: Border.all(color: isDark ? const Color(0xFF28282A) : AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
      clipBehavior: isFullScreen ? Clip.none : Clip.antiAlias,
      child: Column(
        mainAxisSize: isExpanded ? MainAxisSize.max : MainAxisSize.min,
        children: [
          // Table Header (Green background with white text)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: isDark ? const Color(0xFF15803D) : AppColors.primary,
            child: Row(
              children: [
                SizedBox(
                  width: 64,
                  child: onSortToggle != null
                      ? InkWell(
                          onTap: onSortToggle,
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
                            decoration: BoxDecoration(
                              color: sortField == BagSortField.bagNumber
                                  ? Colors.white.withValues(alpha: 0.2)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text(
                                    'ល.រ',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  Icon(
                                    sortField == BagSortField.bagNumber
                                        ? (isDescending ? Icons.arrow_downward : Icons.arrow_upward)
                                        : Icons.unfold_more,
                                    color: sortField == BagSortField.bagNumber ? Colors.white : Colors.white70,
                                    size: 14,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : const Text(
                          'ល.រ',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                ),
                Expanded(
                  child: onSortWeightToggle != null
                      ? Center(
                          child: InkWell(
                            onTap: onSortWeightToggle,
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 8),
                              decoration: BoxDecoration(
                                color: sortField == BagSortField.weight
                                    ? Colors.white.withValues(alpha: 0.2)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      'ទម្ងន់ (kg)',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(width: 3),
                                    Icon(
                                      sortField == BagSortField.weight
                                          ? (isDescending ? Icons.arrow_downward : Icons.arrow_upward)
                                          : Icons.unfold_more,
                                      color: sortField == BagSortField.weight ? Colors.white : Colors.white70,
                                      size: 14,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        )
                      : const Text(
                          'ទម្ងន់ (kg)',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                ),
                SizedBox(
                  width: 85,
                  child: Text(
                    'ម៉ោងកត់',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                SizedBox(
                  width: 85,
                  child: Text(
                    'សកម្មភាព',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Scrollable Bag Rows
          if (isExpanded)
            Expanded(child: listView)
          else
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: listView,
            ),
        ],
      ),
    );
  }
}
