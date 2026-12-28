import 'package:app/utils/order_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatINR', () {
    test('plain thousands', () {
      expect(formatINR(1999), '₹1,999');
      expect(formatINR(1000), '₹1,000');
      expect(formatINR(99), '₹99');
      expect(formatINR(0), '₹0');
    });

    test('en-IN grouping: last 3 digits then groups of 2', () {
      expect(formatINR(1234567), '₹12,34,567');
      expect(formatINR(100000), '₹1,00,000');
      expect(formatINR(5200), '₹5,200');
    });

    test('fractions up to 2 decimals, trailing zeros trimmed', () {
      expect(formatINR(2500.5), '₹2,500.5');
      expect(formatINR(100.25), '₹100.25');
      expect(formatINR(100.0), '₹100');
    });

    test('negatives keep the sign after the rupee symbol', () {
      expect(formatINR(-5), '₹-5');
    });

    test('rounding carries into the integer part', () {
      expect(formatINR(1.999), '₹2');
      expect(formatINR(99.995), '₹100');
      expect(formatINR(2.675), '₹2.68');
    });
  });
}
