import 'package:intl/intl.dart';

/// Utility for formatting and parsing currency values.
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _khrFormat = NumberFormat('#,###', 'en_US');
  static final NumberFormat _usdFormat = NumberFormat('#,##0.00', 'en_US');

  /// Format KHR amount (stored as int, no decimals).
  /// Example: 1200 -> "1,200៛"
  static String formatKhr(int amount) {
    return '${_khrFormat.format(amount)}៛';
  }

  /// Format KHR amount with prefix symbol.
  /// Example: 1200 -> "៛1,200"
  static String formatKhrPrefix(int amount) {
    return '៛${_khrFormat.format(amount)}';
  }

  /// Format USD amount (stored as cents int, 2 decimals).
  /// Example: 150 (cents) -> "$1.50"
  static String formatUsd(int cents) {
    final dollars = cents / 100.0;
    return '\$${_usdFormat.format(dollars)}';
  }

  /// Format USD from a double value.
  /// Example: 1.50 -> "$1.50"
  static String formatUsdFromDouble(double amount) {
    return '\$${_usdFormat.format(amount)}';
  }

  /// Convert KHR amount to USD based on exchange rate (e.g. 4100).
  static double khrToUsd(num khrAmount, double exchangeRate) {
    if (exchangeRate <= 0) return 0.0;
    return khrAmount / exchangeRate;
  }

  /// Convert USD amount to KHR based on exchange rate (e.g. 4100).
  static int usdToKhr(double usdAmount, double exchangeRate) {
    return (usdAmount * exchangeRate).round();
  }

  /// Format dual currency: e.g. "18,218,400៛ ($4,443.51)"
  static String formatDualKhrUsd(num khrAmount, double exchangeRate) {
    final khrStr = formatKhr(khrAmount.round());
    if (exchangeRate <= 0) return khrStr;
    final usdStr = formatUsdFromDouble(khrToUsd(khrAmount, exchangeRate));
    return '$khrStr ($usdStr)';
  }

  /// Format exchange rate: e.g. "1$ = 4,100៛"
  static String formatExchangeRate(double exchangeRate) {
    return '1\$ = ${_khrFormat.format(exchangeRate.round())}៛';
  }

  /// Format a generic amount with currency code.
  static String formatAmount(int amount, String currency) {
    if (currency.toUpperCase() == 'USD') {
      return formatUsd(amount);
    }
    return formatKhr(amount);
  }

  /// Parse a KHR currency string back to int.
  /// Handles: "1,200៛", "៛1,200", "1200", "1,200"
  static int? parseKhr(String value) {
    try {
      final cleaned = value
          .replaceAll('៛', '')
          .replaceAll(',', '')
          .replaceAll(' ', '')
          .trim();
      if (cleaned.isEmpty) return null;
      return int.tryParse(cleaned);
    } catch (_) {
      return null;
    }
  }

  /// Parse a USD currency string back to cents (int).
  /// Handles: "$1.50", "1.50", "$1,234.56"
  static int? parseUsdToCents(String value) {
    try {
      final cleaned = value
          .replaceAll('\$', '')
          .replaceAll(',', '')
          .replaceAll(' ', '')
          .trim();
      if (cleaned.isEmpty) return null;
      final dollars = double.tryParse(cleaned);
      if (dollars == null) return null;
      return (dollars * 100).round();
    } catch (_) {
      return null;
    }
  }

  /// Format a number with thousands separator (no currency symbol).
  static String formatNumber(int number) {
    return _khrFormat.format(number);
  }
}
