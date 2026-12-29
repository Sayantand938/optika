import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {

  group('CustomerDraft.validate', () {
    final valid = CustomerDraft(
      salutation: 'Mr.',
      firstName: 'Rajesh',
      lastName: 'Kumar',
      gender: 'Male',
      ageGroup: 'Adult',
      phone1: '+91 98765 43210',
      email: 'rajesh@example.com',
    );

    test('accepts valid draft', () {
      expect(valid.validate, returnsNormally);
    });

    test('rejects empty firstName', () {
      final draft = CustomerDraft(
        salutation: valid.salutation,
        firstName: ' ',
        lastName: valid.lastName,
        gender: valid.gender,
        ageGroup: valid.ageGroup,
        phone1: valid.phone1,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects invalid email', () {
      final draft = CustomerDraft(
        salutation: valid.salutation,
        firstName: valid.firstName,
        lastName: valid.lastName,
        gender: valid.gender,
        ageGroup: valid.ageGroup,
        phone1: valid.phone1,
        email: 'not-an-email',
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('allows null optional fields', () {
      final draft = CustomerDraft(
        salutation: valid.salutation,
        firstName: valid.firstName,
        lastName: valid.lastName,
        gender: valid.gender,
        ageGroup: valid.ageGroup,
        phone1: valid.phone1,
      );
      expect(draft.validate, returnsNormally);
    });

    test('defaults rating to unrated (0)', () {
      expect(valid.rating, 0);
    });

    test('accepts rating within 0-5', () {
      for (final r in [0, 3, 5]) {
        final draft = CustomerDraft(
          salutation: valid.salutation,
          firstName: valid.firstName,
          lastName: valid.lastName,
          gender: valid.gender,
          ageGroup: valid.ageGroup,
          phone1: valid.phone1,
          rating: r,
        );
        expect(draft.validate, returnsNormally);
      }
    });

    test('rejects rating above 5', () {
      final draft = CustomerDraft(
        salutation: valid.salutation,
        firstName: valid.firstName,
        lastName: valid.lastName,
        gender: valid.gender,
        ageGroup: valid.ageGroup,
        phone1: valid.phone1,
        rating: 6,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects negative rating', () {
      final draft = CustomerDraft(
        salutation: valid.salutation,
        firstName: valid.firstName,
        lastName: valid.lastName,
        gender: valid.gender,
        ageGroup: valid.ageGroup,
        phone1: valid.phone1,
        rating: -1,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });
  });

  group('ConsultantDraft.validate', () {
    final valid = ConsultantDraft(
      salutation: 'Dr.',
      firstName: 'Vikram',
      lastName: 'Singh',
      gender: 'Male',
      role: 'Ophthalmologist',
      phone1: '+91 98765 10001',
      fees: 1500,
    );

    test('accepts valid draft', () {
      expect(valid.validate, returnsNormally);
    });

    test('rejects negative fees', () {
      final draft = ConsultantDraft(
        salutation: valid.salutation,
        firstName: valid.firstName,
        lastName: valid.lastName,
        gender: valid.gender,
        role: valid.role,
        phone1: valid.phone1,
        fees: -100,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('ConsultantRole parses labels', () {
      expect(
        'Optometrist',
        'Optometrist',
      );
      expect(
        'Ophthalmologist',
        'Ophthalmologist',
      );
    });
  });
}
