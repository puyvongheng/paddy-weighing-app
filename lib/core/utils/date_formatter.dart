import 'package:intl/intl.dart';

/// Utility for formatting dates in Khmer style.
class DateFormatter {
  DateFormatter._();

  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  static final DateFormat _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm');
  static final DateFormat _timeFormat = DateFormat('HH:mm');
  static final DateFormat _monthYearFormat = DateFormat('MM/yyyy');
  static final DateFormat _dayMonthFormat = DateFormat('dd/MM');

  /// Format a date as dd/MM/yyyy.
  static String formatDate(DateTime date) {
    return _dateFormat.format(date);
  }

  /// Format a date with time as dd/MM/yyyy HH:mm.
  static String formatDateTime(DateTime date) {
    return _dateTimeFormat.format(date);
  }

  /// Format time only as HH:mm.
  static String formatTime(DateTime date) {
    return _timeFormat.format(date);
  }

  /// Format as month/year (MM/yyyy).
  static String formatMonthYear(DateTime date) {
    return _monthYearFormat.format(date);
  }

  /// Format as day/month (dd/MM).
  static String formatDayMonth(DateTime date) {
    return _dayMonthFormat.format(date);
  }

  /// Format a relative date in Khmer.
  /// Returns ថ្ងៃនេះ (today), ម្សិលមិញ (yesterday), ម្សិលម៉្ម៉ៃ (day before yesterday),
  /// or the formatted date for older dates.
  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final difference = today.difference(target).inDays;

    if (difference == 0) {
      return 'ថ្ងៃនេះ';
    } else if (difference == 1) {
      return 'ម្សិលមិញ';
    } else if (difference == 2) {
      return 'ម្សិលម៉្ម៉ៃ';
    } else if (difference == -1) {
      return 'ថ្ងៃស្អែក';
    } else if (difference > 0 && difference <= 7) {
      return '$differenceថ្ងៃមុន';
    } else {
      return formatDate(date);
    }
  }

  /// Format a relative date with time.
  static String formatRelativeDateTime(DateTime date) {
    final relative = formatRelativeDate(date);
    final time = formatTime(date);
    return '$relative $time';
  }

  /// Format a date range as "dd/MM/yyyy - dd/MM/yyyy".
  static String formatDateRange(DateTime start, DateTime end) {
    return '${formatDate(start)} - ${formatDate(end)}';
  }

  /// Format a date range with Khmer label.
  static String formatDateRangeKhmer(DateTime start, DateTime end) {
    return 'ពី ${formatDate(start)} ដល់ ${formatDate(end)}';
  }

  /// Get Khmer day of week name.
  static String getDayOfWeekKhmer(DateTime date) {
    const days = [
      'ច័ន្ទ',
      'អង្គារ',
      'ពុធ',
      'ព្រហស្បតិ៍',
      'សុក្រ',
      'សៅរ៍',
      'អាទិត្យ',
    ];
    return days[date.weekday - 1];
  }

  /// Get Khmer month name.
  static String getMonthKhmer(int month) {
    const months = [
      'មករា',
      'កុម្ភៈ',
      'មីនា',
      'មេសា',
      'ឧសភា',
      'មិថុនា',
      'កក្កដា',
      'សីហា',
      'កញ្ញា',
      'តុលា',
      'វិច្ឆិកា',
      'ធ្នូ',
    ];
    return months[month - 1];
  }
}
