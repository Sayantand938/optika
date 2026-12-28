import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/data/mock_consultants.dart';
import 'package:app/data/mock_customers.dart';
import 'package:app/repositories/in_memory_consultant_repository.dart';
import 'package:app/repositories/in_memory_customer_repository.dart';

void main() {
  group('InMemoryCustomerRepository', () {
    late InMemoryCustomerRepository repo;

    setUp(() => repo = InMemoryCustomerRepository(seed: mockCustomers));

    test(
      'list returns the seed and search filters case-insensitively',
      () async {
        final all = await repo.list();
        expect(all.length, 6);

        final byName = await repo.list(search: 'PRIYA');
        expect(byName.length, 1);
        expect(byName.first.firstName, 'Priya');

        final byPhone = await repo.list(search: '98765 44444');
        expect(byPhone.length, 1);
        expect(byPhone.first.firstName, 'Sunita');

        final byAddress = await repo.list(search: 'kolkata');
        expect(byAddress.length, 1);

        expect(await repo.list(search: 'zzz'), isEmpty);
      },
    );

    test('getById returns the record or null', () async {
      expect((await repo.getById('c1'))?.firstName, 'Rajesh');
      expect(await repo.getById('nope'), isNull);
    });

    test('create validates the draft, assigns an id, and persists', () async {
      const invalid = CustomerDraft(
        salutation: Salutation.mr,
        firstName: '',
        lastName: 'Kumar',
        gender: Gender.male,
        ageGroup: AgeGroup.adult,
        phone1: '+91 90000 00000',
      );
      expect(() => repo.create(invalid), throwsA(isA<ValidationException>()));

      const draft = CustomerDraft(
        salutation: Salutation.ms,
        firstName: 'Test',
        lastName: 'User',
        gender: Gender.female,
        ageGroup: AgeGroup.adult,
        phone1: '+91 90000 00000',
      );
      final created = await repo.create(draft);
      expect(created.id, isNotEmpty);
      expect((await repo.getById(created.id))?.firstName, 'Test');
      expect((await repo.list()).length, 7);
    });

    test(
      'update replaces the record; unknown id throws NotFoundException',
      () async {
        const draft = CustomerDraft(
          salutation: Salutation.mr,
          firstName: 'Rajesh',
          lastName: 'Kumar-Updated',
          gender: Gender.male,
          ageGroup: AgeGroup.adult,
          phone1: '+91 98765 43210',
        );
        final updated = await repo.update('c1', draft);
        expect(updated.lastName, 'Kumar-Updated');
        expect((await repo.getById('c1'))?.lastName, 'Kumar-Updated');

        expect(
          () => repo.update('nope', draft),
          throwsA(isA<NotFoundException>()),
        );
      },
    );

    test(
      'delete removes the record; unknown id throws NotFoundException',
      () async {
        await repo.delete('c1');
        expect(await repo.getById('c1'), isNull);
        expect((await repo.list()).length, 5);
        expect(() => repo.delete('c1'), throwsA(isA<NotFoundException>()));
      },
    );
  });

  group('InMemoryConsultantRepository', () {
    late InMemoryConsultantRepository repo;

    setUp(() => repo = InMemoryConsultantRepository(seed: mockConsultants));

    test('list returns the seed and search matches role too', () async {
      expect((await repo.list()).length, 5);

      final byRole = await repo.list(search: 'ophthalmologist');
      expect(byRole.length, 2);

      final byName = await repo.list(search: 'meera');
      expect(byName.length, 1);
      expect(byName.first.lastName, 'Nair');
    });

    test('create validates fees and persists', () async {
      const negativeFees = ConsultantDraft(
        salutation: Salutation.dr,
        firstName: 'Test',
        lastName: 'Doc',
        gender: Gender.male,
        role: ConsultantRole.optometrist,
        phone1: '+91 90000 00000',
        fees: -5,
      );
      expect(
        () => repo.create(negativeFees),
        throwsA(isA<ValidationException>()),
      );

      const draft = ConsultantDraft(
        salutation: Salutation.dr,
        firstName: 'Test',
        lastName: 'Doc',
        gender: Gender.female,
        role: ConsultantRole.ophthalmologist,
        phone1: '+91 90000 00000',
        fees: 1200,
      );
      final created = await repo.create(draft);
      expect(created.fees, 1200);
      expect((await repo.list()).length, 6);
    });

    test('update and delete throw NotFoundException for unknown ids', () async {
      const draft = ConsultantDraft(
        salutation: Salutation.dr,
        firstName: 'Test',
        lastName: 'Doc',
        gender: Gender.male,
        role: ConsultantRole.optometrist,
        phone1: '+91 90000 00000',
        fees: 500,
      );
      expect(
        () => repo.update('nope', draft),
        throwsA(isA<NotFoundException>()),
      );
      expect(() => repo.delete('nope'), throwsA(isA<NotFoundException>()));

      await repo.delete('dr1');
      expect(await repo.getById('dr1'), isNull);
    });
  });
}
