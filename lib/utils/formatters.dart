import 'app_strings.dart';

/// Display formatting shared by the order / payment / profile screens.
class Formatters {
  Formatters._();

  /// "Rs 1,500": thousands separators, no decimals.
  static String rupees(int amount) {
    final digits = amount.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    final sign = amount < 0 ? '-' : '';
    return '${AppStrings.currency} $sign$buffer';
  }

  /// "dd-MM-yyyy" (e.g. "05-03-2026"), local time.
  static String date(DateTime value) {
    final local = value.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(local.day)}-${two(local.month)}-${local.year}';
  }
}
