/// Utility for formatting, parsing, and validating weight values.
class WeightFormatter {
  WeightFormatter._();

  /// Maximum reasonable weight in kg.
  static const double maxWeight = 99999.99;

  /// Format a weight value with kg suffix.
  /// Example: 150.5 -> "150.5 kg", 100.0 -> "100 kg"
  static String format(double weight) {
    if (weight == weight.truncateToDouble()) {
      return '${weight.toInt()} kg';
    }
    // Up to 2 decimal places, remove trailing zeros
    final formatted = weight.toStringAsFixed(2);
    final trimmed = formatted.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    return '$trimmed kg';
  }

  /// Format weight without the kg suffix.
  static String formatRaw(double weight) {
    if (weight == weight.truncateToDouble()) {
      return weight.toInt().toString();
    }
    final formatted = weight.toStringAsFixed(2);
    return formatted.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  /// Format weight with thousands separator and kg suffix.
  /// Example: 1500.5 -> "1,500.5 kg"
  static String formatWithSeparator(double weight) {
    final raw = formatRaw(weight);
    final parts = raw.split('.');
    final intPart = parts[0];

    // Add thousands separator
    final buffer = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(intPart[i]);
    }

    if (parts.length > 1) {
      buffer.write('.${parts[1]}');
    }

    return '$buffer kg';
  }

  /// Parse a weight string to double.
  /// Handles: "150.5 kg", "150.5", "1,500.5 kg"
  static double? parse(String value) {
    try {
      final cleaned = value
          .replaceAll('kg', '')
          .replaceAll(',', '')
          .replaceAll(' ', '')
          .trim();
      if (cleaned.isEmpty) return null;
      return double.tryParse(cleaned);
    } catch (_) {
      return null;
    }
  }

  /// Validate a weight value.
  /// Returns null if valid, or an error message (in Khmer) if invalid.
  static String? validate(double? weight) {
    if (weight == null) {
      return 'សូមបញ្ចូលទម្ងន់';
    }
    if (weight <= 0) {
      return 'ទម្ងន់ត្រូវតែធំជាង ០';
    }
    if (weight > maxWeight) {
      return 'ទម្ងន់ធំពេកហើយ (អតិបរមា ${maxWeight.toInt()} kg)';
    }
    return null;
  }

  /// Validate a weight string input.
  static String? validateString(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'សូមបញ្ចូលទម្ងន់';
    }
    final weight = parse(value);
    return validate(weight);
  }
}
