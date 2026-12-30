import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';

/// Layout type based on screen width.
enum LayoutType {
  compact,
  standard,
  tablet,
  expanded,
}

/// Responsive layout widget that provides layout type based on available width.
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.builder,
  });

  /// Builder that receives the [LayoutType] and [BoxConstraints].
  final Widget Function(BuildContext context, LayoutType layoutType, BoxConstraints constraints) builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layoutType = getLayoutType(constraints.maxWidth);
        return builder(context, layoutType, constraints);
      },
    );
  }

  /// Determine layout type from width.
  static LayoutType getLayoutType(double width) {
    if (width < AppConstants.compactMaxWidth) {
      return LayoutType.compact;
    } else if (width < AppConstants.standardMaxWidth) {
      return LayoutType.standard;
    } else if (width < AppConstants.tabletMaxWidth) {
      return LayoutType.tablet;
    } else {
      return LayoutType.expanded;
    }
  }

  /// Check if width is compact.
  static bool isCompact(double width) => width < AppConstants.compactMaxWidth;

  /// Check if width is at least standard.
  static bool isStandard(double width) =>
      width >= AppConstants.compactMaxWidth && width < AppConstants.standardMaxWidth;

  /// Check if width is tablet or wider.
  static bool isTabletOrWider(double width) => width >= AppConstants.standardMaxWidth;

  /// Check if width is expanded.
  static bool isExpanded(double width) => width >= AppConstants.tabletMaxWidth;

  /// Get number of grid columns based on layout.
  static int getGridColumns(double width) {
    final type = getLayoutType(width);
    switch (type) {
      case LayoutType.compact:
        return 1;
      case LayoutType.standard:
        return 2;
      case LayoutType.tablet:
        return 3;
      case LayoutType.expanded:
        return 4;
    }
  }

  /// Get horizontal padding based on layout.
  static double getHorizontalPadding(double width) {
    final type = getLayoutType(width);
    switch (type) {
      case LayoutType.compact:
        return 12;
      case LayoutType.standard:
        return 16;
      case LayoutType.tablet:
        return 24;
      case LayoutType.expanded:
        return 32;
    }
  }
}
