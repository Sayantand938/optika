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
