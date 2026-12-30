import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';

/// Reusable gradient summary card for dashboard totals and key metrics,
/// matching the mobile app mockup styling.
class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    this.icon,
    this.imageAsset,
    required this.title,
    required this.value,
    this.unit,
    this.gradient,
    this.backgroundColor,
    this.onTap,
  }) : assert(icon != null || imageAsset != null, 'Either icon or imageAsset must be provided');

  /// Icon displayed on the card (if [imageAsset] is not provided).
  final IconData? icon;

  /// Optional image asset displayed on the card.
  final String? imageAsset;

  /// Title text in Khmer (e.g. ចំនួនបាវសរុប, ទម្ងន់សរុប).
  final String title;

  /// Large value display (e.g. 158, 7,860, 9,432,000).
  final String value;

  /// Optional unit suffix (e.g. បាវ, kg, ៛, ជុំ).
  final String? unit;

  /// Optional gradient for vibrant card styling.
  final List<Color>? gradient;

  /// Fallback background color if gradient is null.
  final Color? backgroundColor;

  /// Optional tap callback.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasGradient = gradient != null && gradient!.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        gradient: hasGradient
            ? LinearGradient(
                colors: gradient!,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: hasGradient ? null : (backgroundColor ?? (isDark ? const Color(0xFF09090B) : Colors.white)),
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        border: isDark ? Border.all(color: const Color(0xFF27272A), width: 1) : null,
        boxShadow: [
          BoxShadow(
            color: (hasGradient ? gradient!.first : Colors.black).withValues(alpha: isDark ? 0.3 : 0.18),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Icon / Image on Left
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: imageAsset != null
                        ? Image.asset(
                            imageAsset!,
                            width: 28,
                            height: 28,
                            fit: BoxFit.contain,
                          )
                        : Icon(
                            icon,
                            color: Colors.white,
                            size: 26,
                          ),
                  ),
                ),
                const SizedBox(width: 10),
                // Text Column on Right
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              value,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.2,
                              ),
                            ),
                            if (unit != null) ...[
                              const SizedBox(width: 4),
                              Text(
                                unit!,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
