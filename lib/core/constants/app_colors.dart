import 'package:flutter/material.dart';

/// Clean Code Monochrome & AMOLED Pure Black Design System
/// Only agricultural brand green is retained per user architecture requirement.
class AppColors {
  AppColors._();

  // Agricultural Brand Green (The ONLY allowed non-monochrome accent)
  static const Color primary = Color(0xFF16A34A);
  static const Color primaryLight = Color(0xFF4ADE80);
  static const Color primaryDark = Color(0xFF15803D);
  static const Color brandGreen = Color(0xFF22C55E);

  // Pure Monochrome Accent
  static const Color secondary = Color(0xFF71717A); // Neutral Zinc
  static const Color secondaryLight = Color(0xFFA1A1AA);
  static const Color secondaryDark = Color(0xFF52525B);

  // Card Gradients (Monochrome & Pure Brand Green)
  static const List<Color> cardGreenGradient = [
    Color(0xFF15803D),
    Color(0xFF22C55E),
  ];

  static const List<Color> cardMonochromeGradient = [
    Color(0xFF18181B),
    Color(0xFF27272A),
  ];

  static const List<Color> cardDarkSurfaceGradient = [
    Color(0xFF111113),
    Color(0xFF1A1A1E),
  ];

  // Mapped for backwards-compatibility without purple/orange/blue clutter
  static const List<Color> cardBlueGradient = [
    Color(0xFF18181B),
    Color(0xFF27272A),
  ];

  static const List<Color> cardOrangeGradient = [
    Color(0xFF15803D),
    Color(0xFF22C55E),
  ];

  static const List<Color> cardPurpleGradient = [
    Color(0xFF18181B),
    Color(0xFF27272A),
  ];

  static const List<Color> primaryButtonGradient = [
    Color(0xFF15803D),
    Color(0xFF16A34A),
  ];

  // Backgrounds & Surfaces
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF4F4F5); // Zinc-100

  // 100% AMOLED Pure Pitch Black (#000000) - Pixels fully OFF on OLED displays
  static const Color darkBackground = Color(0xFF000000); 
  static const Color darkSurface = Color(0xFF09090B); // Pure deep Zinc-950
  static const Color darkSurfaceVariant = Color(0xFF141417); 
  static const Color darkElevated = Color(0xFF1C1C20); 

  // Monochrome Typography
  static const Color textPrimary = Color(0xFF09090B);
  static const Color textSecondary = Color(0xFF71717A);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnDark = Color(0xFFFFFFFF);
  static const Color textOnDarkSecondary = Color(0xFFA1A1AA);
  static const Color textOnDarkMuted = Color(0xFF71717A);

  // Semantic Colors (Clean High-Contrast)
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFF2B1214);
  static const Color success = Color(0xFF22C55E);
  static const Color successLight = Color(0xFF0E2A18);
  static const Color warning = Color(0xFFE4E4E7);
  static const Color warningLight = Color(0xFF1F1F23);
  static const Color info = Color(0xFF4ADE80);
  static const Color infoLight = Color(0xFF0E2A18);

  // Payment Status (Clean Monochrome + Brand Green)
  static const Color statusPaid = Color(0xFF22C55E);
  static const Color statusPaidBackground = Color(0xFF0E2A18);
  static const Color statusUnpaid = Color(0xFFEF4444);
  static const Color statusUnpaidBackground = Color(0xFF2B1214);
  static const Color statusPartial = Color(0xFFA1A1AA);
  static const Color statusPartialBackground = Color(0xFF1F1F23);

  // Borders & Dividers
  static const Color border = Color(0xFFE4E4E7);
  static const Color divider = Color(0xFFE4E4E7);
  static const Color darkBorder = Color(0xFF27272A); // Sleek 1px Zinc-800
  static const Color darkDivider = Color(0xFF1F1F23);
}
