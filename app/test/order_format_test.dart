import 'package:app/utils/order_format.dart';
import 'package:engine/engine.dart';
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

  group('formatPrescription', () {
    test('formats like the React template literal', () {
      const p = Prescription(
        odSph: -1.5,
        odCyl: -0.5,
        odAxis: 90,
        osSph: -2.0,
        osCyl: 0.0,
        osAxis: 85,
        pd: 63,
      );
      expect(
        formatPrescription(p),
        'OD -1.5 / -0.5 × 90   OS -2 / 0 × 85   PD 63',
      );
    });

    test('whole numbers render without a decimal point', () {
      const p = Prescription(
        odSph: 2,
        odCyl: 0,
        odAxis: 180,
        osSph: 1.25,
        osCyl: -0.75,
        osAxis: 1,
        pd: 60.5,
      );
      expect(
        formatPrescription(p),
        'OD 2 / 0 × 180   OS 1.25 / -0.75 × 1   PD 60.5',
      );
    });
  });
}
