import 'package:flutter/services.dart';

/// Phone number inputs: digits only, capped at 10 digits (Indian
/// mobile number length). Shared by the customer and consultant forms.
final phoneInputFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(10),
];

/// Formats a number the way the React design does with
/// `value.toLocaleString('en-IN')`: last group of 3 digits, then groups
/// of 2 (e.g. 1500 -> "1,500", 100000 -> "1,00,000"). Fractional values
/// keep up to 3 decimal digits with trailing zeros stripped, like
/// toLocaleString's default (e.g. 2500.5 -> "2,500.5").
String formatEnIn(num value) {
  final negative = value < 0;
  final abs = value.abs();
  final intPart = abs.truncateToDouble();
  var fraction = '';
  if (abs > intPart) {
    fraction = (abs - intPart).toStringAsFixed(3).substring(1);
    while (fraction.endsWith('0')) {
      fraction = fraction.substring(0, fraction.length - 1);
    }
    if (fraction == '.') fraction = '';
  }
  final digits = intPart.toStringAsFixed(0);
  if (digits.length <= 3) {
    final plain = '$digits$fraction';
    return negative ? '-$plain' : plain;
  }
  final last3 = digits.substring(digits.length - 3);
  var rest = digits.substring(0, digits.length - 3);
  // Collect the 2-digit groups least-significant first, then reverse —
  // accumulating into a StringBuffer without reversing scrambles the
  // order for 8+ digit amounts (1,23,45,678 not 1,45,23,678).
  final groups = <String>[];
  while (rest.length > 2) {
    groups.add(rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  groups.add(rest);
  final grouped = '${groups.reversed.join(',')},$last3$fraction';
  return negative ? '-$grouped' : grouped;
}

/// Rupee amount as shown in the React tables/previews: ₹1,500.
String formatInr(num value) => '₹${formatEnIn(value)}';

/// Salutation + first + last name, e.g. 'Mr. Rajesh Kumar'.
String formatPersonName(String salutation, String first, String last) =>
    '$salutation $first $last';

/// Capitalizes the first letter ('draft' -> 'Draft'); empty-safe.
String formatCapitalized(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

/// Date as shown in the appointments list/preview: 29 Dec 2026.
/// Manual formatting (no intl dependency), same approach as the order
/// wizard's yyyy-MM-dd helper.
String formatDate(DateTime d) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}
