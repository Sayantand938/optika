import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Appointments (docs/features/appointments.md): draft validation,
/// the status transition rule, and the managed time-slot dropdown key.
void main() {
  final date = DateTime(2026, 12, 30);

  AppointmentDraft baseDraft() => AppointmentDraft(
        date: date,
        timeSlot: '10:00 AM',
        customerId: 'c1',
        consultantId: 'dr1',
      );

  group('AppointmentDraft.validate', () {
    test('accepts a complete draft', () {
      expect(baseDraft().validate, returnsNormally);
    });

    test('accepts a draft without a time slot (current scope)', () {
      final d = AppointmentDraft(
        date: date,
        customerId: 'c1',
        consultantId: 'dr1',
      );
      expect(d.validate, returnsNormally);
      expect(d.timeSlot, isNull);
    });

    test('rejects a blank time slot when one is provided', () {
      final d = AppointmentDraft(
        date: date,
        timeSlot: '  ',
        customerId: 'c1',
        consultantId: 'dr1',
      );
      expect(
        d.validate,
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('timeSlot'),
          ),
        ),
      );
    });

    test('rejects an empty customer id', () {
      final d = AppointmentDraft(
        date: date,
        timeSlot: '10:00 AM',
        customerId: '',
        consultantId: 'dr1',
      );
      expect(d.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects an empty consultant id', () {
      final d = AppointmentDraft(
        date: date,
        timeSlot: '10:00 AM',
        customerId: 'c1',
        consultantId: '',
      );
      expect(d.validate, throwsA(isA<ValidationException>()));
    });
  });

  group('AppointmentStatus', () {
    test('fromLabel round-trips every status', () {
      for (final s in AppointmentStatus.values) {
        expect(AppointmentStatus.fromLabel(s.label), s);
      }
    });

    test('fromLabel rejects an unknown label', () {
      expect(
        () => AppointmentStatus.fromLabel('nope'),
        throwsA(isA<ValidationException>()),
      );
    });

    test('cancelled and completed are terminal', () {
      expect(AppointmentStatus.scheduled.isTerminal, isFalse);
      expect(AppointmentStatus.cancelled.isTerminal, isTrue);
      expect(AppointmentStatus.completed.isTerminal, isTrue);
    });
  });

  group('requireLegalTransition', () {
    test('scheduled moves to cancelled or completed', () {
      expect(
        () => requireLegalTransition(
          AppointmentStatus.scheduled,
          AppointmentStatus.cancelled,
        ),
        returnsNormally,
      );
      expect(
        () => requireLegalTransition(
          AppointmentStatus.scheduled,
          AppointmentStatus.completed,
        ),
        returnsNormally,
      );
    });

    test('same-state is a no-op', () {
      expect(
        () => requireLegalTransition(
          AppointmentStatus.scheduled,
          AppointmentStatus.scheduled,
        ),
        returnsNormally,
      );
    });

    test('terminal states cannot move anywhere', () {
      for (final from in [
        AppointmentStatus.cancelled,
        AppointmentStatus.completed,
      ]) {
        for (final to in AppointmentStatus.values) {
          if (from == to) continue;
          expect(
            () => requireLegalTransition(from, to),
            throwsA(isA<ValidationException>()),
            reason: '$from -> $to must be rejected',
          );
        }
      }
    });
  });

  group('appointment_time_slot dropdown key', () {
    test('is a valid managed key with a display name', () {
      expect(DropdownCatalog.isValidKey('appointment_time_slot'), isTrue);
      expect(
        DropdownCatalog.displayName('appointment_time_slot'),
        'Appointment Time Slot',
      );
    });

    test('has non-empty default labels', () {
      final defaults = DropdownCatalog.defaultsFor('appointment_time_slot');
      expect(defaults, isNotEmpty);
      expect(defaults, contains('09:00 AM'));
    });
  });

  group('requireNoDoubleBooking', () {
    Appointment existing({
      String id = 'a1',
      String consultantId = 'dr1',
      DateTime? day,
      String? slot = '10:00 AM',
      AppointmentStatus status = AppointmentStatus.scheduled,
    }) =>
        Appointment(
          id: id,
          date: day ?? date,
          timeSlot: slot,
          customerId: 'c1',
          consultantId: consultantId,
          status: status,
          createdAt: DateTime(2026, 12, 28),
        );

    test('blocks same consultant, same day, same slot', () {
      expect(
        () => requireNoDoubleBooking([existing()], baseDraft()),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('Double booking'),
          ),
        ),
      );
    });

    test('compares dates date-only (time of day ignored)', () {
      final later = Appointment(
        id: 'a1',
        date: DateTime(2026, 12, 30, 23, 59),
        timeSlot: '10:00 AM',
        customerId: 'c1',
        consultantId: 'dr1',
        createdAt: DateTime(2026, 12, 28),
      );
      expect(
        () => requireNoDoubleBooking([later], baseDraft()),
        throwsA(isA<ValidationException>()),
      );
    });

    test('different slot, day, or consultant is fine', () {
      expect(
        () => requireNoDoubleBooking(
          [existing(slot: '11:00 AM')],
          baseDraft(),
        ),
        returnsNormally,
      );
      expect(
        () => requireNoDoubleBooking(
          [existing(day: DateTime(2026, 12, 31))],
          baseDraft(),
        ),
        returnsNormally,
      );
      expect(
        () => requireNoDoubleBooking(
          [existing(consultantId: 'dr2')],
          baseDraft(),
        ),
        returnsNormally,
      );
    });

    test('cancelled and completed appointments never block', () {
      expect(
        () => requireNoDoubleBooking(
          [existing(status: AppointmentStatus.cancelled)],
          baseDraft(),
        ),
        returnsNormally,
      );
      expect(
        () => requireNoDoubleBooking(
          [existing(status: AppointmentStatus.completed)],
          baseDraft(),
        ),
        returnsNormally,
      );
    });

    test('slot-less appointments never block (rule needs slots)', () {
      final slotless = AppointmentDraft(
        date: date,
        customerId: 'c1',
        consultantId: 'dr1',
      );
      // Both slot-less: same consultant, same day — no conflict.
      expect(
        () => requireNoDoubleBooking(
          [existing(slot: null)],
          slotless,
        ),
        returnsNormally,
      );
      // Slotted existing vs slot-less draft: no conflict either.
      expect(
        () => requireNoDoubleBooking([existing()], slotless),
        returnsNormally,
      );
    });

    test('excludeId skips the record being edited', () {
      expect(
        () => requireNoDoubleBooking(
          [existing(id: 'a1')],
          baseDraft(),
          excludeId: 'a1',
        ),
        returnsNormally,
      );
      expect(
        () => requireNoDoubleBooking(
          [existing(id: 'a1'), existing(id: 'a2')],
          baseDraft(),
          excludeId: 'a1',
        ),
        throwsA(isA<ValidationException>()),
      );
    });
  });
}
