import '../../../../core/utils/currency_formatter.dart';

/// Supported application currencies
enum AppCurrency {
  khr,
  usd,
  dual;

  String get labelKh {
    switch (this) {
      case AppCurrency.khr:
        return 'រៀល (៛)';
      case AppCurrency.usd:
        return 'ដុល្លារ (\$)';
      case AppCurrency.dual:
        return 'ទាំងពីរ (៛ & \$)';
    }
  }

  String get subtitleKh {
    switch (this) {
      case AppCurrency.khr:
        return 'បង្ហាញជាប្រាក់រៀលសុទ្ធ (លំនាំដើម)';
      case AppCurrency.usd:
        return 'បង្ហាញជាប្រាក់ដុល្លារអាមេរិក';
      case AppCurrency.dual:
        return 'បង្ហាញទាំងប្រាក់រៀល និងប្រាក់ដុល្លារព្រមគ្នា';
    }
  }

  String get symbol {
    switch (this) {
      case AppCurrency.khr:
        return '៛';
      case AppCurrency.usd:
        return '\$';
      case AppCurrency.dual:
        return '៛/\$';
    }
  }

  static AppCurrency fromStorageString(String? val) {
    if (val == 'USD') return AppCurrency.usd;
    if (val == 'DUAL') return AppCurrency.dual;
    return AppCurrency.khr;
  }

  String toStorageString() {
    switch (this) {
      case AppCurrency.usd:
        return 'USD';
      case AppCurrency.dual:
        return 'DUAL';
      case AppCurrency.khr:
        return 'KHR';
    }
  }
}

/// Holds currency configuration and conversion logic
class CurrencySettings {
  final AppCurrency currency;
  final double exchangeRate; // KHR per 1 USD, default 4100.0

  const CurrencySettings({
    this.currency = AppCurrency.khr,
    this.exchangeRate = 4100.0,
  });

  CurrencySettings copyWith({
    AppCurrency? currency,
    double? exchangeRate,
  }) {
    return CurrencySettings(
      currency: currency ?? this.currency,
      exchangeRate: exchangeRate ?? this.exchangeRate,
    );
  }

  /// Formats an amount specified in KHR according to active currency settings
  String formatKhrAmount(num khrAmount, {double? customRate}) {
    final rate = (customRate != null && customRate > 0) ? customRate : exchangeRate;
    switch (currency) {
      case AppCurrency.khr:
        return CurrencyFormatter.formatKhr(khrAmount.round());
      case AppCurrency.usd:
        final usd = rate > 0 ? khrAmount / rate : 0.0;
        return CurrencyFormatter.formatUsdFromDouble(usd);
      case AppCurrency.dual:
        return CurrencyFormatter.formatDualKhrUsd(khrAmount, rate);
    }
  }

  /// Converts KHR amount to USD using active exchange rate
  double toUsd(num khrAmount, {double? customRate}) {
    final rate = (customRate != null && customRate > 0) ? customRate : exchangeRate;
    return CurrencyFormatter.khrToUsd(khrAmount, rate);
  }

  /// Converts USD amount to KHR using active exchange rate
  int toKhr(double usdAmount, {double? customRate}) {
    final rate = (customRate != null && customRate > 0) ? customRate : exchangeRate;
    return CurrencyFormatter.usdToKhr(usdAmount, rate);
  }

  /// Formatted exchange rate string, e.g. "1$ = 4,100៛"
  String get exchangeRateText => CurrencyFormatter.formatExchangeRate(exchangeRate);
}
