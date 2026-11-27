import 'package:nukkad_mart/core/constants/app_constants.dart';

class Formatters {
  Formatters._();

  /// Formats a rupee amount with Indian digit grouping, e.g. 149000 -> ₹1,49,000.
  static String inr(num amount, {bool withSymbol = true}) {
    final rounded = amount.round();
    final negative = rounded < 0;
    final digits = rounded.abs().toString();

    String grouped;
    if (digits.length <= 3) {
      grouped = digits;
    } else {
      final last3 = digits.substring(digits.length - 3);
      var rest = digits.substring(0, digits.length - 3);
      final parts = <String>[];
      while (rest.length > 2) {
        parts.insert(0, rest.substring(rest.length - 2));
        rest = rest.substring(0, rest.length - 2);
      }
      if (rest.isNotEmpty) parts.insert(0, rest);
      grouped = '${parts.join(',')},$last3';
    }
    final value = withSymbol
        ? '${AppConstants.currencySymbol}$grouped'
        : grouped;
    return negative ? '-$value' : value;
  }

  static const _months = [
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

  /// e.g. 19 Nov 2026
  static String date(DateTime d) =>
      '${d.day} ${_months[d.month - 1]} ${d.year}';

  /// e.g. 19 Nov 2026, 4:05 PM
  static String dateTime(DateTime d) {
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = d.minute.toString().padLeft(2, '0');
    final period = d.hour < 12 ? 'AM' : 'PM';
    return '${date(d)}, $hour:$minute $period';
  }

  /// Percentage off between MRP and selling price, or null when not discounted.
  static int? discountPercent(num price, num? mrp) {
    if (mrp == null || mrp <= price || mrp <= 0) return null;
    return (((mrp - price) / mrp) * 100).round();
  }

  /// 9876543210 -> +91 98765 43210
  static String phone(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    final local = digits.length > 10
        ? digits.substring(digits.length - 10)
        : digits;
    if (local.length != 10) return raw;
    return '+91 ${local.substring(0, 5)} ${local.substring(5)}';
  }

  /// "Rohit Sharma" -> "RS"
  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts[1][0]).toUpperCase();
  }
}
