/// App-wide constants for the Rice Weight Manager.
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'កម្មវិធីកត់ត្រាថ្លឹងស្រូវ';
  static const String appNameEn = 'Rice Weight Manager';
  static const String appVersion = '1.0.0';

  // Responsive Breakpoints (dp)
  static const double compactMaxWidth = 360;
  static const double standardMaxWidth = 600;
  static const double tabletMaxWidth = 840;

  // Breakpoint ranges
  static const double compactMin = 0;
  static const double compactMax = 359;
  static const double standardMin = 360;
  static const double standardMax = 599;
  static const double tabletMin = 600;
  static const double tabletMax = 839;
  static const double expandedMin = 840;

  // Default Values
  static const int defaultRicePriceKhr = 1200;
  static const String defaultCurrency = 'KHR';

  // UI Constants
  static const double minTouchTarget = 48.0;
  static const double cardBorderRadius = 16.0;
  static const double cardBorderRadiusLarge = 20.0;
  static const double buttonBorderRadius = 12.0;
  static const double inputBorderRadius = 12.0;
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;

  // Currency Symbols
  static const String khrSymbol = '៛';
  static const String usdSymbol = '\$';

  // Weight
  static const String weightUnit = 'kg';
  static const double maxReasonableWeight = 99999.99;
  static const int weightDecimalPlaces = 2;

  // Pagination
  static const int defaultPageSize = 20;
}
