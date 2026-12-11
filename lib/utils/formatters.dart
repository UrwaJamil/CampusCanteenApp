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

  /// "h:mm a" (e.g. "2:05 PM", "12:00 AM"), local time.
  static String time12(DateTime value) {
    final local = value.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final suffix = local.hour < 12 ? AppStrings.amUpper : AppStrings.pmUpper;
    return '$hour:$minute $suffix';
  }

  /// "dd/MM/yyyy" (Reviews, e.g. "20/12/2020"), local time.
  static String dateSlash(DateTime value) {
    final local = value.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(local.day)}/${two(local.month)}/${local.year}';
  }

  /// Stat card number with at least 2 digits ("05", "20", "120").
  static String twoDigits(int n) => n.toString().padLeft(2, '0');

  /// Notification time: under 1 min "Just now", under 1 h "20 min ago",
  /// under 24 h "3 hr ago", else "1 day ago" / "4 days ago". A future
  /// time (clock skew) counts as now.
  static String relativeTime(DateTime at, DateTime now) {
    final diff = now.difference(at);
    if (diff.inMinutes < 1) return AppStrings.justNow;
    if (diff.inHours < 1) return AppStrings.minutesAgo(diff.inMinutes);
    if (diff.inDays < 1) return AppStrings.hoursAgo(diff.inHours);
    return AppStrings.daysAgo(diff.inDays);
  }

  static const List<String> _monthsShort = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// "MMM d, yyyy" (admin Profile reviews, e.g. "Jan 24, 2024"), local.
  static String monthDayYear(DateTime value) {
    final local = value.toLocal();
    return '${_monthsShort[local.month - 1]} ${local.day}, ${local.year}';
  }

  /// Rating with one decimal ("4.5", "5.0"): admin Profile.
  static String rating(double value) => value.toStringAsFixed(1);

  /// Rating without a trailing ".0" ("5", "4.5"): notification texts.
  static String ratingShort(double value) =>
      value == value.roundToDouble() ? '${value.round()}' : rating(value);
}
