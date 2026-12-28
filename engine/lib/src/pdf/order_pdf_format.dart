// Formatting helpers for the order PDF — extracted from the document
// builder so the grouping rules are unit-testable.

const _monthNames = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// Formats [value] as rupees with Indian digit grouping (last group of
/// 3 digits, then groups of 2) and up to 3 fraction digits with
/// trailing zeros stripped, mirroring the app's formatEnIn:
/// 1500 -> ₹1,500, 100000 -> ₹1,00,000, 12345678 -> ₹1,23,45,678,
/// 2500.5 -> ₹2,500.5.
String formatPdfMoney(num value) {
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
  var grouped = digits;
  if (digits.length > 3) {
    final last3 = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    // Collect the 2-digit groups least-significant first, then reverse
    // — accumulating into a StringBuffer without reversing scrambles
    // the order for 8+ digit amounts.
    final groups = <String>[];
    while (rest.length > 2) {
      groups.add(rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    groups.add(rest);
    grouped = '${groups.reversed.join(',')},$last3';
  }
  return '₹${negative ? '-' : ''}$grouped$fraction';
}

/// Formats [d] as 'd MMM y' (e.g. '30 Dec 2026'), no intl dependency.
String formatPdfDate(DateTime d) =>
    '${d.day} ${_monthNames[d.month - 1]} ${d.year}';
