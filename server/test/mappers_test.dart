import 'package:engine/engine.dart';
import 'package:server/src/mappers.dart';
import 'package:test/test.dart';

void main() {
  group('customer mapping', () {
    final row = {
      'id': 'c1',
      'salutation': 'Mr.',
      'first_name': 'Rajesh',
      'last_name': 'Kumar',
      'gender': 'Male',
      'age_group': 'Adult',
      'phone1': '+91 98765 43210',
      'phone2': null,
      'email': 'rajesh@example.com',
      'address': null,
    };

    test('row -> model -> API JSON round-trips', () {
      final customer = customerFromRow(row);
      expect(customer.fullName, 'Rajesh Kumar');
      final api = customerToApi(customer);
      expect(api['firstName'], 'Rajesh');
      expect(api['ageGroup'], 'Adult');
      expect(api['phone2'], isNull);
    });

    test('API JSON -> draft -> row uses snake_case keys', () {
      final draft = customerDraftFromApi({
        'salutation': 'Ms.',
        'firstName': 'Priya',
        'lastName': 'Sharma',
        'gender': 'Female',
        'ageGroup': 'Teen',
        'phone1': '+91 90000 00000',
      });
      final row = customerDraftToRow(draft);
      expect(row['first_name'], 'Priya');
      expect(row['age_group'], 'Teen');
      expect(row.containsKey('firstName'), isFalse);
    });

    test('rejects missing required fields', () {
      expect(
        () => customerDraftFromApi({'salutation': 'Mr.'}),
        throwsA(isA<ValidationException>()),
      );
    });

    test('rejects invalid enum labels', () {
      expect(
        () => customerDraftFromApi({
          'salutation': 'Sir',
          'firstName': 'A',
          'lastName': 'B',
          'gender': 'Male',
          'ageGroup': 'Adult',
          'phone1': '123',
        }),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('consultant mapping', () {
    test('row -> model handles numeric fees', () {
      final consultant = consultantFromRow({
        'id': 'd1',
        'salutation': 'Dr.',
        'first_name': 'Vikram',
        'last_name': 'Singh',
        'gender': 'Male',
        'role': 'Ophthalmologist',
        'phone1': '+91 98765 10001',
        'phone2': null,
        'email': null,
        'address': null,
        'fees': 1500,
      });
      expect(consultant.fees, 1500.0);
      expect(consultant.role, ConsultantRole.ophthalmologist);
    });

    test('API JSON -> draft parses fees', () {
      final draft = consultantDraftFromApi({
        'salutation': 'Dr.',
        'firstName': 'Meera',
        'lastName': 'Nair',
        'gender': 'Female',
        'role': 'Optometrist',
        'phone1': '+91 90000 00000',
        'fees': 800,
      });
      expect(draft.fees, 800.0);
      expect(draft.role, ConsultantRole.optometrist);
    });
  });
}
