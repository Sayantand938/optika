import 'package:app/utils/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatEnIn', () {
    test('groups the last 3 digits, then groups of 2', () {
      expect(formatEnIn(1500), '1,500');
      expect(formatEnIn(100000), '1,00,000');
      expect(formatEnIn(1234567), '12,34,567');
    });

    test('8+ digit amounts keep the group order (regression)', () {
      // The original StringBuffer accumulation emitted the 2-digit
      // groups least-significant first without reversing them.
      expect(formatEnIn(12345678), '1,23,45,678');
      expect(formatEnIn(123456789), '12,34,56,789');
    });

    test('fractions keep up to 3 digits, trailing zeros stripped', () {
      expect(formatEnIn(2500.5), '2,500.5');
      expect(formatEnIn(2500.25), '2,500.25');
      expect(formatEnIn(2500.0), '2,500');
    });

    test('zero and negatives', () {
      expect(formatEnIn(0), '0');
      expect(formatEnIn(-1500), '-1,500');
    });
  });

  group('formatInr', () {
    test('prefixes the rupee sign', () {
      expect(formatInr(1500), '₹1,500');
    });
  });

  group('formatDate', () {
    test('formats as d MMM y', () {
      expect(formatDate(DateTime(2026, 12, 29)), '29 Dec 2026');
      expect(formatDate(DateTime(2026, 1, 5)), '5 Jan 2026');
    });
  });
}
