import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  group('ShopDetailsDraft.validate', () {
    final valid = ShopDetailsDraft(
      name: 'Optika Opticals',
      ownerName: 'Sayantan Das',
      phone1: '+91 98765 43210',
      gstNumber: '29ABCDE1234F1Z5',
    );

    test('accepts a valid draft', () {
      expect(valid.validate, returnsNormally);
    });

    test('accepts optional fields when present', () {
      final draft = ShopDetailsDraft(
        name: valid.name,
        ownerName: valid.ownerName,
        phone1: valid.phone1,
        phone2: '+91 91234 56780',
        email: 'shop@optika.example',
        address: '42 MG Road, Bangalore',
        gstNumber: valid.gstNumber,
      );
      expect(draft.validate, returnsNormally);
    });

    test('rejects empty name', () {
      final draft = ShopDetailsDraft(
        name: ' ',
        ownerName: valid.ownerName,
        phone1: valid.phone1,
        gstNumber: valid.gstNumber,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects empty ownerName', () {
      final draft = ShopDetailsDraft(
        name: valid.name,
        ownerName: '',
        phone1: valid.phone1,
        gstNumber: valid.gstNumber,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects empty phone1', () {
      final draft = ShopDetailsDraft(
        name: valid.name,
        ownerName: valid.ownerName,
        phone1: '',
        gstNumber: valid.gstNumber,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects invalid email', () {
      final draft = ShopDetailsDraft(
        name: valid.name,
        ownerName: valid.ownerName,
        phone1: valid.phone1,
        email: 'not-an-email',
        gstNumber: valid.gstNumber,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects empty GST number', () {
      final draft = ShopDetailsDraft(
        name: valid.name,
        ownerName: valid.ownerName,
        phone1: valid.phone1,
        gstNumber: ' ',
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects malformed GST number', () {
      for (final gst in ['123', '29ABCDE1234F1Z', '29ABCDE1234F1Z55']) {
        final draft = ShopDetailsDraft(
          name: valid.name,
          ownerName: valid.ownerName,
          phone1: valid.phone1,
          gstNumber: gst,
        );
        expect(draft.validate, throwsA(isA<ValidationException>()));
      }
    });

    test('normalizes the GST number to uppercase', () {
      final draft = ShopDetailsDraft(
        name: valid.name,
        ownerName: valid.ownerName,
        phone1: valid.phone1,
        gstNumber: '  29abcde1234f1z5 ',
      );
      expect(draft.normalizedGst, '29ABCDE1234F1Z5');
      expect(draft.validate, returnsNormally);
    });
  });
}
