import 'package:app/repositories/in_memory_appointment_repository.dart';
import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// In-memory AppointmentRepository tests (docs/features/appointments.md):
/// draft validation, CRUD, and the status transition rule.
void main() {
  final date = DateTime(2026, 12, 30);

  AppointmentDraft draft({String slot = '10:00 AM'}) => AppointmentDraft(
        date: date,
        timeSlot: slot,
        customerId: 'c1',
        consultantId: 'dr1',
      );

  group('create', () {
    test('validates the draft and starts scheduled', () async {
      final repo = InMemoryAppointmentRepository();
      final created = await repo.create(draft());
      expect(created.id, isNotEmpty);
      expect(created.status, AppointmentStatus.scheduled);
      expect(created.timeSlot, '10:00 AM');
      expect(created.customerId, 'c1');
    });

    test('rejects an invalid draft', () async {
      final repo = InMemoryAppointmentRepository();
      await expectLater(
        repo.create(
          AppointmentDraft(
            date: date,
            timeSlot: '',
            customerId: 'c1',
            consultantId: 'dr1',
          ),
        ),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('list / getById', () {
    test('lists everything and finds by id', () async {
      final repo = InMemoryAppointmentRepository();
      final a = await repo.create(draft());
      final b = await repo.create(draft(slot: '11:00 AM'));
      expect(await repo.list(), hasLength(2));
      expect((await repo.getById(a.id))?.timeSlot, '10:00 AM');
      expect((await repo.getById(b.id))?.timeSlot, '11:00 AM');
      expect(await repo.getById('nope'), isNull);
    });
  });

  group('update', () {
    test('replaces fields but preserves status and createdAt', () async {
      final repo = InMemoryAppointmentRepository();
      final created = await repo.create(draft());
      await repo.setStatus(created.id, AppointmentStatus.completed);
      final updated = await repo.update(
        created.id,
        draft(slot: '02:00 PM'),
      );
      expect(updated.timeSlot, '02:00 PM');
      expect(updated.status, AppointmentStatus.completed);
      expect(updated.createdAt, created.createdAt);
    });

    test('throws NotFoundException for a missing id', () async {
      final repo = InMemoryAppointmentRepository();
      await expectLater(
        repo.update('nope', draft()),
        throwsA(isA<NotFoundException>()),
      );
    });
  });

  group('setStatus transitions', () {
    test('scheduled moves to cancelled and completed', () async {
      final repo = InMemoryAppointmentRepository();
      final a = await repo.create(draft());
      final b = await repo.create(draft(slot: '11:00 AM'));
      expect(
        (await repo.setStatus(a.id, AppointmentStatus.cancelled)).status,
        AppointmentStatus.cancelled,
      );
      expect(
        (await repo.setStatus(b.id, AppointmentStatus.completed)).status,
        AppointmentStatus.completed,
      );
    });

    test('same-state is a no-op', () async {
      final repo = InMemoryAppointmentRepository();
      final a = await repo.create(draft());
      final again = await repo.setStatus(a.id, AppointmentStatus.scheduled);
      expect(again.status, AppointmentStatus.scheduled);
    });

    test('terminal states cannot move', () async {
      final repo = InMemoryAppointmentRepository();
      final a = await repo.create(draft());
      await repo.setStatus(a.id, AppointmentStatus.cancelled);
      await expectLater(
        repo.setStatus(a.id, AppointmentStatus.completed),
        throwsA(isA<ValidationException>()),
      );
      await expectLater(
        repo.setStatus(a.id, AppointmentStatus.scheduled),
        throwsA(isA<ValidationException>()),
      );
    });

    test('throws NotFoundException for a missing id', () async {
      final repo = InMemoryAppointmentRepository();
      await expectLater(
        repo.setStatus('nope', AppointmentStatus.cancelled),
        throwsA(isA<NotFoundException>()),
      );
    });
  });

  group('delete', () {
    test('removes the record', () async {
      final repo = InMemoryAppointmentRepository();
      final a = await repo.create(draft());
      await repo.delete(a.id);
      expect(await repo.list(), isEmpty);
      expect(await repo.getById(a.id), isNull);
    });

    test('throws NotFoundException for a missing id', () async {
      final repo = InMemoryAppointmentRepository();
      await expectLater(
        repo.delete('nope'),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}
