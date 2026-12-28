import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  group('Salutation', () {
    test('parses valid labels', () {
      expect(Salutation.fromLabel('Mr.'), Salutation.mr);
      expect(Salutation.fromLabel('Dr.'), Salutation.dr);
    });

    test('rejects invalid label', () {
      expect(
        () => Salutation.fromLabel('Sir'),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('CustomerDraft.validate', () {
    final valid = CustomerDraft(
      salutation: Salutation.mr,
      firstName: 'Rajesh',
      lastName: 'Kumar',
      gender: Gender.male,
      ageGroup: AgeGroup.adult,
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
      salutation: Salutation.dr,
      firstName: 'Vikram',
      lastName: 'Singh',
      gender: Gender.male,
      role: ConsultantRole.ophthalmologist,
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
        ConsultantRole.fromLabel('Optometrist'),
        ConsultantRole.optometrist,
      );
      expect(
        ConsultantRole.fromLabel('Ophthalmologist'),
        ConsultantRole.ophthalmologist,
      );
    });
  });
}
