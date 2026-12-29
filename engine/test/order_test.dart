import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  group('OrderStatus', () {
    test('parses valid labels', () {
      expect(OrderStatus.fromLabel('draft'), OrderStatus.draft);
      expect(OrderStatus.fromLabel('placed'), OrderStatus.placed);
      expect(OrderStatus.fromLabel('ready'), OrderStatus.ready);
      expect(OrderStatus.fromLabel('delivered'), OrderStatus.delivered);
      expect(OrderStatus.fromLabel('cancelled'), OrderStatus.cancelled);
    });

    test('rejects invalid label', () {
      expect(
        () => OrderStatus.fromLabel('pending'),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('OrderDraft.validate', () {
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);

    test('accepts a valid draft', () {
      final draft = OrderDraft(
        customerId: 'c1',
        orderDate: todayOnly,
      );
      expect(draft.validate, returnsNormally);
    });

    test('accepts a past order date', () {
      final draft = OrderDraft(
        customerId: 'c1',
        orderDate: todayOnly.subtract(const Duration(days: 30)),
      );
      expect(draft.validate, returnsNormally);
    });

    test('rejects an empty customerId', () {
      final draft = OrderDraft(customerId: '  ', orderDate: todayOnly);
      expect(
        draft.validate,
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('customerId'),
          ),
        ),
      );
    });

    test('rejects a future order date', () {
      final draft = OrderDraft(
        customerId: 'c1',
        orderDate: todayOnly.add(const Duration(days: 1)),
      );
      expect(
        draft.validate,
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('future'),
          ),
        ),
      );
    });

    test('accepts an optional notes field', () {
      final draft = OrderDraft(
        customerId: 'c1',
        orderDate: todayOnly,
        notes: 'Prefers morning pickup',
      );
      expect(draft.validate, returnsNormally);
      expect(draft.notes, 'Prefers morning pickup');
    });

    test('defaults the order prefix to ABC', () {
      final draft = OrderDraft(customerId: 'c1', orderDate: todayOnly);
      expect(draft.orderPrefix, 'ABC');
      expect(draft.orderSeq, isNull); // auto-assigned on create
    });

    test('rejects an empty order prefix', () {
      final draft = OrderDraft(
        customerId: 'c1',
        orderDate: todayOnly,
        orderPrefix: ' ',
      );
      expect(
        draft.validate,
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('orderPrefix'),
          ),
        ),
      );
    });

    test('rejects an order seq below 1', () {
      final draft = OrderDraft(
        customerId: 'c1',
        orderDate: todayOnly,
        orderSeq: 0,
      );
      expect(
        draft.validate,
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('orderSeq'),
          ),
        ),
      );
    });

    test('accepts a custom prefix of any length and a manual seq', () {
      final draft = OrderDraft(
        customerId: 'c1',
        orderDate: todayOnly,
        orderPrefix: 'A',
        orderSeq: 12,
      );
      expect(draft.validate, returnsNormally);
    });
  });

  group('OrderDetailsDraft.validate', () {
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    const prescription = PrescriptionDraft(
      odSph: -2.25,
      odCyl: -0.75,
      odAxis: 90,
      osSph: -2.0,
      osCyl: -0.5,
      osAxis: 85,
      add: 1.0,
    );

    test('accepts consultation mode with consultant and date', () {
      final draft = OrderDetailsDraft(
        walkIn: false,
        consultantId: 'k1',
        consultationDate: todayOnly,
        prescription: prescription,
      );
      expect(draft.validate, returnsNormally);
      expect(draft.effectiveConsultantId, 'k1');
      expect(draft.effectiveConsultationDate, todayOnly);
    });

    test('accepts walk-in mode without consultant and date', () {
      final draft = OrderDetailsDraft(
        walkIn: true,
        prescription: prescription,
      );
      expect(draft.validate, returnsNormally);
      expect(draft.effectiveConsultantId, isNull);
      expect(draft.effectiveConsultationDate, isNull);
    });

    test('walk-in nulls out consultant and date even if provided', () {
      final draft = OrderDetailsDraft(
        walkIn: true,
        consultantId: 'k1',
        consultationDate: todayOnly,
        prescription: prescription,
      );
      expect(draft.effectiveConsultantId, isNull);
      expect(draft.effectiveConsultationDate, isNull);
    });

    test('rejects consultation mode without a consultant', () {
      final draft = OrderDetailsDraft(
        walkIn: false,
        consultationDate: todayOnly,
        prescription: prescription,
      );
      expect(
        draft.validate,
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('consultantId'),
          ),
        ),
      );
    });

    test('rejects consultation mode without a consultation date', () {
      final draft = OrderDetailsDraft(
        walkIn: false,
        consultantId: 'k1',
        prescription: prescription,
      );
      expect(
        draft.validate,
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('consultationDate'),
          ),
        ),
      );
    });

    test('rejects a future consultation date', () {
      final draft = OrderDetailsDraft(
        walkIn: false,
        consultantId: 'k1',
        consultationDate: todayOnly.add(const Duration(days: 1)),
        prescription: prescription,
      );
      expect(
        draft.validate,
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('future'),
          ),
        ),
      );
    });

    test('rejects an invalid prescription in walk-in mode', () {
      const badPrescription = PrescriptionDraft(
        odSph: -2.25,
        odCyl: -0.75,
        odAxis: 200,
        osSph: -2.0,
        osCyl: -0.5,
        osAxis: 85,
        add: 1.0,
      );
      final draft = OrderDetailsDraft(
        walkIn: true,
        prescription: badPrescription,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });
  });
}
