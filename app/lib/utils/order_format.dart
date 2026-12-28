import 'package:engine/engine.dart';

/// Rupee formatting — port of `formatINR` in
/// web/src/stores/orderUtils.ts (₹ + en-IN digit grouping: the last
/// 3 digits, then groups of 2). No intl dependency: the grouping is
/// done manually.
String formatINR(double value) {
  // Round to 2 decimals FIRST so a fraction that rounds up to 100
  // carries into the integer part (1.999 → ₹2, not ₹1.1).
  final rounded = (value * 100).round() / 100;
  final negative = rounded < 0;
  final abs = rounded.abs();
  final intPart = abs.truncate();
  final frac = abs - intPart;
  final grouped = _groupEnIn(intPart.toString());
  return '₹${negative ? '-' : ''}$grouped${_formatFraction(frac)}';
}

/// en-IN grouping: 1234567 → 12,34,567.
String _groupEnIn(String digits) {
  if (digits.length <= 3) return digits;
  final last3 = digits.substring(digits.length - 3);
  var rest = digits.substring(0, digits.length - 3);
  final groups = <String>[];
  while (rest.length > 2) {
    groups.add(rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) groups.add(rest);
  return '${groups.reversed.join(',')},$last3';
}

/// Up to 2 fraction digits, trailing zeros trimmed (0.5 → '.5',
/// 0.25 → '.25', 0 → '').
String _formatFraction(double frac) {
  if (frac == 0) return '';
  var s = (frac * 100).round().toString().padLeft(2, '0');
  while (s.endsWith('0')) {
    s = s.substring(0, s.length - 1);
  }
  return '.$s';
}

/// One-line prescription text — port of `formatPrescription` in
/// web/src/stores/orderUtils.ts. Numbers render the way React's
/// template literals do (2.0 → '2', 2.5 → '2.5', -0 → '0').
String formatPrescription(Prescription p) =>
    'OD ${_num(p.odSph)} / ${_num(p.odCyl)} × ${p.odAxis}   '
    'OS ${_num(p.osSph)} / ${_num(p.osCyl)} × ${p.osAxis}   '
    'PD ${_num(p.pd)}';

String _num(double value) =>
    value == value.truncateToDouble() ? value.toInt().toString() : '$value';
