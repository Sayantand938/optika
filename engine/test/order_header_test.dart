import 'package:engine/engine.dart';
import 'package:test/test.dart';

import 'fake_order_repository.dart';

void main() {
  late FakeOrderRepository repo;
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

  setUp(() => repo = FakeOrderRepository());

  Future<Order> createDraft({String prefix = 'ABC', int? seq}) =>
      repo.create(
        OrderDraft(
          customerId: 'c1',
          orderDate: todayOnly,
          orderPrefix: prefix,
          orderSeq: seq,
        ),
      );

  group('updateHeader', () {
    test('applies new header fields to a draft order', () async {
      final created = await createDraft(prefix: 'ABC', seq: 1);
      final updated = await repo.updateHeader(
        created.id,
        OrderHeaderDraft(
          customerId: 'c2',
          orderDate: todayOnly,
          orderPrefix: 'XYZ',
          orderSeq: 5,
          priority: 'urgent',
          notes: 'changed',
        ),
      );
      expect(updated.customerId, 'c2');
      expect(updated.orderPrefix, 'XYZ');
      expect(updated.orderSeq, 5);
      expect(updated.orderNumber, 'XYZ-5');
      expect(updated.priority, 'urgent');
      expect(updated.notes, 'changed');
      // Untouched fields preserved.
      expect(updated.status, OrderStatus.draft);
      expect(updated.id, created.id);
    });

    test('preserves step-2 fields when updating the header', () async {
      final created = await createDraft();
      await repo.updateDetails(
        created.id,
        OrderDetailsDraft(
          walkIn: false,
          consultantId: 'k1',
          consultationDate: todayOnly,
          prescription: prescription,
        ),
      );
      final updated = await repo.updateHeader(
        created.id,
        OrderHeaderDraft(
          customerId: 'c1',
          orderDate: todayOnly,
          orderPrefix: 'ABC',
          orderSeq: 1,
          priority: 'normal',
        ),
      );
      expect(updated.consultantId, 'k1');
      expect(updated.prescription, isNotNull);
    });

    test('rejects a duplicate order ID from another order', () async {
      await createDraft(prefix: 'ABC', seq: 1);
      final second = await createDraft(prefix: 'ABC', seq: 2);
      expect(
        () => repo.updateHeader(
          second.id,
          OrderHeaderDraft(
            customerId: 'c1',
            orderDate: todayOnly,
            orderPrefix: 'ABC',
            orderSeq: 1, // collides with the first order
            priority: 'normal',
          ),
        ),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('ABC-1'),
          ),
        ),
      );
    });

    test('allows keeping the same order ID (self-collision ok)', () async {
      final created = await createDraft(prefix: 'ABC', seq: 1);
      final updated = await repo.updateHeader(
        created.id,
        OrderHeaderDraft(
          customerId: 'c9',
          orderDate: todayOnly,
          orderPrefix: 'ABC',
          orderSeq: 1, // same as current — must not self-collide
          priority: 'normal',
        ),
      );
      expect(updated.customerId, 'c9');
      expect(updated.orderNumber, 'ABC-1');
    });

    test('throws NotFoundException for a missing order', () async {
      expect(
        () => repo.updateHeader(
          'nope',
          OrderHeaderDraft(
            customerId: 'c1',
            orderDate: todayOnly,
            orderPrefix: 'ABC',
            orderSeq: 1,
            priority: 'normal',
          ),
        ),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('rejects edits on a confirmed order', () async {
      final created = await createDraft();
      await repo.confirm(created.id);
      expect(
        () => repo.updateHeader(
          created.id,
          OrderHeaderDraft(
            customerId: 'c1',
            orderDate: todayOnly,
            orderPrefix: 'ABC',
            orderSeq: 1,
            priority: 'normal',
          ),
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test('validates the header draft', () async {
      final created = await createDraft();
      expect(
        () => repo.updateHeader(
          created.id,
          OrderHeaderDraft(
            customerId: '',
            orderDate: todayOnly,
            orderPrefix: 'ABC',
            orderSeq: 1,
            priority: 'normal',
          ),
        ),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => repo.updateHeader(
          created.id,
          OrderHeaderDraft(
            customerId: 'c1',
            orderDate: todayOnly,
            orderPrefix: 'ABC',
            orderSeq: 0,
            priority: 'normal',
          ),
        ),
        throwsA(isA<ValidationException>()),
      );
    });
  });
}
