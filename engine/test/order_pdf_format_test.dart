import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  group('formatPdfMoney', () {
    test('groups the last 3 digits, then groups of 2', () {
      expect(formatPdfMoney(1500), '₹1,500');
      expect(formatPdfMoney(100000), '₹1,00,000');
      expect(formatPdfMoney(1234567), '₹12,34,567');
    });

    test('8+ digit amounts keep the group order (regression)', () {
      // The original StringBuffer accumulation emitted the 2-digit
      // groups least-significant first without reversing them.
      expect(formatPdfMoney(12345678), '₹1,23,45,678');
      expect(formatPdfMoney(123456789), '₹12,34,56,789');
    });

    test('fractions keep up to 3 digits, trailing zeros stripped', () {
      expect(formatPdfMoney(2500.5), '₹2,500.5');
      expect(formatPdfMoney(2500.25), '₹2,500.25');
      expect(formatPdfMoney(2500.0), '₹2,500');
    });

    test('zero and negatives', () {
      expect(formatPdfMoney(0), '₹0');
      expect(formatPdfMoney(-500), '₹-500');
    });
  });

  group('formatPdfDate', () {
    test('formats as d MMM y', () {
      expect(formatPdfDate(DateTime(2026, 12, 30)), '30 Dec 2026');
      expect(formatPdfDate(DateTime(2026, 1, 5)), '5 Jan 2026');
    });
  });
}
