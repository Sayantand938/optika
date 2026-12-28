/// Formats a number the way the React design does with
/// `value.toLocaleString('en-IN')`: last group of 3 digits, then groups
/// of 2 (e.g. 1500 -> "1,500", 100000 -> "1,00,000").
String formatEnIn(num value) {
  final negative = value < 0;
  final digits = value.abs().toStringAsFixed(0);
  if (digits.length <= 3) {
    return negative ? '-$digits' : digits;
  }
  final last3 = digits.substring(digits.length - 3);
  var rest = digits.substring(0, digits.length - 3);
  final buffer = StringBuffer();
  while (rest.length > 2) {
    buffer.write(',');
    buffer.write(rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  final grouped = '$rest${buffer.toString()},$last3';
  return negative ? '-$grouped' : grouped;
}

/// Rupee amount as shown in the React tables/previews: ₹1,500.
String formatInr(num value) => '₹${formatEnIn(value)}';
