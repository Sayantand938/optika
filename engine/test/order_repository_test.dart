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

  test('create persists a draft order with assigned id', () async {
    final order = await createDraft();
    expect(order.id, isNotEmpty);
    expect(order.status, OrderStatus.draft);
    expect(order.customerId, 'c1');
    expect(order.orderDate, todayOnly);
    expect(order.consultantId, isNull);
    expect(order.prescription, isNull);
  });

  test('create validates the draft', () async {
    expect(
      () => repo.create(
        OrderDraft(
          customerId: 'c1',
          orderDate: todayOnly.add(const Duration(days: 1)),
        ),
      ),
      throwsA(isA<ValidationException>()),
    );
  });

  test('getById returns null for a missing order', () async {
    expect(await repo.getById('nope'), isNull);
  });

  test('getById returns a stored order', () async {
    final created = await createDraft();
    final fetched = await repo.getById(created.id);
    expect(fetched, isNotNull);
    expect(fetched!.id, created.id);
  });

  test('list returns orders newest first', () async {
    await createDraft();
    final second = await repo.create(
      OrderDraft(customerId: 'c2', orderDate: todayOnly),
    );
    final orders = await repo.list();
    expect(orders.length, 2);
    expect(orders.first.id, second.id);
  });

  group('order ID sequencing', () {
    test('orderNumber is prefix-seq', () async {
      final order = await createDraft(prefix: 'ABC', seq: 7);
      expect(order.orderNumber, 'ABC-7');
    });

    test('nextSeq returns 1 for a brand-new prefix', () async {
      expect(await repo.nextSeq('DEF'), 1);
    });

    test('create auto-assigns seq 1 for a new prefix', () async {
      final order = await createDraft(prefix: 'DEF');
      expect(order.orderSeq, 1);
      expect(order.orderNumber, 'DEF-1');
    });

    test('nextSeq is max existing + 1, skipping manually chosen numbers',
        () async {
      await createDraft(prefix: 'ABC', seq: 1);
      await createDraft(prefix: 'ABC', seq: 2);
      await createDraft(prefix: 'ABC', seq: 5); // manual skip
      expect(await repo.nextSeq('ABC'), 6);
      final auto = await createDraft(prefix: 'ABC');
      expect(auto.orderNumber, 'ABC-6');
    });

    test('sequences are independent per prefix', () async {
      await createDraft(prefix: 'ABC', seq: 3);
      expect(await repo.nextSeq('ABC'), 4);
      expect(await repo.nextSeq('DEF'), 1);
    });

    test('create rejects a duplicate order ID', () async {
      await createDraft(prefix: 'ABC', seq: 1);
      expect(
        () => createDraft(prefix: 'ABC', seq: 1),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('ABC-1'),
          ),
        ),
      );
    });

    test('create rejects seq below 1', () async {
      expect(
        () => createDraft(prefix: 'ABC', seq: 0),
        throwsA(isA<ValidationException>()),
      );
    });

    test('create rejects an empty prefix', () async {
      expect(
        () => repo.create(
          OrderDraft(
            customerId: 'c1',
            orderDate: todayOnly,
            orderPrefix: '  ',
          ),
        ),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  test('updateDetails applies consultation mode', () async {
    final created = await createDraft();
    final updated = await repo.updateDetails(
      created.id,
      OrderDetailsDraft(
        walkIn: false,
        consultantId: 'k1',
        consultationDate: todayOnly,
        prescription: prescription,
      ),
    );
    expect(updated.consultantId, 'k1');
    expect(updated.consultationDate, todayOnly);
    expect(updated.prescription, isNotNull);
    expect(updated.prescription!.odSph, -2.25);
    expect(updated.prescription!.add, 1.0);
    expect(updated.prescription!.odNearSph, -1.25);
    // step 1 fields are untouched
    expect(updated.customerId, 'c1');
    expect(updated.status, OrderStatus.draft);
    expect(updated.orderNumber, created.orderNumber);
  });

  test('updateDetails applies walk-in mode with null consultant/date', () async {
    final created = await createDraft();
    final updated = await repo.updateDetails(
      created.id,
      OrderDetailsDraft(walkIn: true, prescription: prescription),
    );
    expect(updated.consultantId, isNull);
    expect(updated.consultationDate, isNull);
    expect(updated.prescription, isNotNull);
  });

  test('updateDetails throws NotFoundException for a missing order', () async {
    expect(
      () => repo.updateDetails(
        'nope',
        OrderDetailsDraft(walkIn: true, prescription: prescription),
      ),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('updateDetails validates the draft', () async {
    final created = await createDraft();
    expect(
      () => repo.updateDetails(
        created.id,
        const OrderDetailsDraft(
          walkIn: false,
          prescription: prescription, // no consultant, no date
        ),
      ),
      throwsA(isA<ValidationException>()),
    );
  });

}
