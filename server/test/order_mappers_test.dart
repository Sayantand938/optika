import 'package:engine/engine.dart';
import 'package:server/src/order_mappers.dart';
import 'package:test/test.dart';

void main() {
  // DateTime.parse on a date-only string yields LOCAL midnight.
  final date = DateTime(2026, 12, 28);

  Map<String, dynamic> row({Map<String, dynamic>? overrides}) => {
        'id': 'o1',
        'customer_id': 'c1',
        'order_date': '2026-12-28',
        'status': 'draft',
        'priority': 'normal',
        'notes': null,
        'created_at': '2026-12-28T10:00:00.000Z',
        'consultant_id': null,
        'consultation_date': null,
        'od_sph': null,
        'od_cyl': null,
        'od_axis': null,
        'os_sph': null,
        'os_cyl': null,
        'os_axis': null,
        'pd': null,
        'order_prefix': 'ABC',
        'order_seq': 1,
        'discount': 0,
        'advance': 0,
        'payment_method': null,
        ...?overrides,
      };

  group('orderFromRow', () {
    test('maps a bare draft row', () {
      final o = orderFromRow(row());
      expect(o.id, 'o1');
      expect(o.customerId, 'c1');
      expect(o.orderDate, date);
      expect(o.status, OrderStatus.draft);
      expect(o.prescription, isNull);
      expect(o.consultantId, isNull);
      expect(o.consultationDate, isNull);
      expect(o.orderPrefix, 'ABC');
      expect(o.orderSeq, 1);
      expect(o.orderNumber, 'ABC-1');
      expect(o.priority, OrderPriority.normal);
      expect(o.discount, 0);
      expect(o.advance, 0);
      expect(o.paymentMethod, isNull);
    });

    test('maps a full row with consultation and prescription', () {
      final o = orderFromRow(row(overrides: {
        'status': 'confirmed',
        'consultant_id': 'k1',
        'consultation_date': '2026-12-20',
        'od_sph': -2.25,
        'od_cyl': -0.75,
        'od_axis': 90,
        'os_sph': -2.0,
        'os_cyl': -0.5,
        'os_axis': 85,
        'pd': 62,
        'order_prefix': 'DEF',
        'order_seq': 7,
      }));
      expect(o.status, OrderStatus.confirmed);
      expect(o.consultantId, 'k1');
      expect(o.consultationDate, DateTime(2026, 12, 20));
      expect(o.prescription!.odSph, -2.25);
      expect(o.prescription!.pd, 62);
      expect(o.orderNumber, 'DEF-7');
    });
  });

  group('orderDraftToRow', () {
    test('maps a minimal draft with a resolved seq', () {
      final draft = OrderDraft(
        customerId: 'c1',
        orderDate: date,
        orderPrefix: 'ABC',
      );
      expect(orderDraftToRow(draft, 3), {
        'customer_id': 'c1',
        'order_date': '2026-12-28',
        'order_prefix': 'ABC',
        'order_seq': 3,
        'priority': 'normal',
        'notes': null,
      });
    });

    test('carries notes and a custom prefix', () {
      final draft = OrderDraft(
        customerId: 'c1',
        orderDate: date,
        orderPrefix: 'XYZ',
        notes: 'morning pickup',
      );
      final map = orderDraftToRow(draft, 1);
      expect(map['order_prefix'], 'XYZ');
      expect(map['order_seq'], 1);
      expect(map['notes'], 'morning pickup');
    });
  });

  group('orderToApi', () {
    test('includes the order ID fields', () {
      final o = orderFromRow(row(overrides: {
        'order_prefix': 'ABC',
        'order_seq': 12,
      }));
      final api = orderToApi(o);
      expect(api['orderPrefix'], 'ABC');
      expect(api['orderSeq'], 12);
      expect(api['orderNumber'], 'ABC-12');
      expect(api['orderDate'], '2026-12-28');
      expect(api['status'], 'draft');
      expect(api['prescription'], isNull);
    });
  });

  group('orderDraftFromApi', () {
    test('defaults the prefix to ABC and seq to auto (null)', () {
      final d = orderDraftFromApi({
        'customerId': 'c1',
        'orderDate': '2026-12-28',
      });
      expect(d.orderPrefix, 'ABC');
      expect(d.orderSeq, isNull);
    });

    test('parses an explicit prefix and seq', () {
      final d = orderDraftFromApi({
        'customerId': 'c1',
        'orderDate': '2026-12-28',
        'orderPrefix': 'DEF',
        'orderSeq': 5,
        'notes': 'n',
      });
      expect(d.orderPrefix, 'DEF');
      expect(d.orderSeq, 5);
      expect(d.notes, 'n');
    });

    test('rejects a missing customerId', () {
      expect(
        () => orderDraftFromApi({'orderDate': '2026-12-28'}),
        throwsA(isA<ValidationException>()),
      );
    });

    test('rejects an empty prefix', () {
      expect(
        () => orderDraftFromApi({
          'customerId': 'c1',
          'orderDate': '2026-12-28',
          'orderPrefix': '',
        }),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('orderDetailsDraftFromApi', () {
    final validPrescription = {
      'odSph': -2.25,
      'odCyl': -0.75,
      'odAxis': 90,
      'osSph': -2.0,
      'osCyl': -0.5,
      'osAxis': 85,
      'pd': 62,
    };

    test('parses a consultation-mode payload', () {
      final d = orderDetailsDraftFromApi({
        'walkIn': false,
        'consultantId': 'k1',
        'consultationDate': '2026-12-20',
        'prescription': validPrescription,
      });
      expect(d.walkIn, isFalse);
      expect(d.consultantId, 'k1');
      expect(d.consultationDate, DateTime(2026, 12, 20));
      expect(d.prescription.odSph, -2.25);
      expect(d.prescription.pd, 62);
    });

    test('parses a walk-in payload', () {
      final d = orderDetailsDraftFromApi({
        'walkIn': true,
        'prescription': validPrescription,
      });
      expect(d.walkIn, isTrue);
      expect(d.effectiveConsultantId, isNull);
      expect(d.effectiveConsultationDate, isNull);
    });

    test('rejects a missing walkIn flag', () {
      expect(
        () => orderDetailsDraftFromApi({'prescription': validPrescription}),
        throwsA(isA<ValidationException>()),
      );
    });

    test('rejects a missing prescription', () {
      expect(
        () => orderDetailsDraftFromApi({'walkIn': true}),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('orderDetailsToRow', () {
    test('maps a walk-in draft to nulls + prescription columns', () {
      final d = OrderDetailsDraft(
        walkIn: true,
        prescription: PrescriptionDraft(
          odSph: -1.5,
          odCyl: 0,
          odAxis: 180,
          osSph: -1.75,
          osCyl: -0.25,
          osAxis: 90,
          pd: 64,
        ),
      );
      expect(orderDetailsToRow(d), {
        'consultant_id': null,
        'consultation_date': null,
        'od_sph': -1.5,
        'od_cyl': 0.0,
        'od_axis': 180,
        'os_sph': -1.75,
        'os_cyl': -0.25,
        'os_axis': 90,
        'pd': 64.0,
      });
    });

    test('maps a consultation-mode draft', () {
      final d = OrderDetailsDraft(
        walkIn: false,
        consultantId: 'k1',
        consultationDate: DateTime.utc(2026, 12, 20),
        prescription: PrescriptionDraft(
          odSph: -2.25,
          odCyl: -0.75,
          odAxis: 90,
          osSph: -2.0,
          osCyl: -0.5,
          osAxis: 85,
          pd: 62,
        ),
      );
      final map = orderDetailsToRow(d);
      expect(map['consultant_id'], 'k1');
      expect(map['consultation_date'], '2026-12-20');
      expect(map['od_sph'], -2.25);
      expect(map['pd'], 62.0);
    });
  });
}
