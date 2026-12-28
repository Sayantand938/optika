import 'package:app/repositories/in_memory_order_repository.dart';
import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final past = DateTime(2024, 1, 15);

  const prescription = PrescriptionDraft(
    odSph: -1.0,
    odCyl: -0.5,
    odAxis: 90,
    osSph: -1.25,
    osCyl: -0.75,
    osAxis: 85,
    pd: 62,
  );

  OrderDraft draft({
    String customerId = 'c1',
    String prefix = 'ABC',
    int? seq,
  }) => OrderDraft(
    customerId: customerId,
    orderDate: past,
    orderPrefix: prefix,
    orderSeq: seq,
  );

  group('InMemoryOrderRepository', () {
    late InMemoryOrderRepository repo;

    setUp(() => repo = InMemoryOrderRepository());

    test('list returns orders newest first', () async {
      final first = await repo.create(draft());
      await Future<void>.delayed(const Duration(milliseconds: 5));
      final second = await repo.create(draft());
      final listed = await repo.list();
      expect(listed.length, 2);
      expect(listed.first.id, second.id);
      expect(listed.last.id, first.id);
    });

    test('create auto-assigns seq; duplicate order ID throws', () async {
      final a = await repo.create(draft());
      expect(a.orderSeq, 1);
      expect(a.status, OrderStatus.draft);
      expect(a.discount, 0);
      expect(a.advance, 0);
      expect(a.paymentMethod, isNull);

      final b = await repo.create(draft());
      expect(b.orderSeq, 2);

      expect(
        () => repo.create(draft(seq: 1)),
        throwsA(isA<ValidationException>()),
      );
    });

    test('nextSeq is per prefix', () async {
      expect(await repo.nextSeq('ABC'), 1);
      await repo.create(draft(prefix: 'ABC'));
      await repo.create(draft(prefix: 'ABC'));
      await repo.create(draft(prefix: 'XYZ'));
      expect(await repo.nextSeq('ABC'), 3);
      expect(await repo.nextSeq('XYZ'), 2);
      expect(await repo.nextSeq('NEW'), 1);
    });

    test('updateDetails stores consultation; walk-in clears it', () async {
      final order = await repo.create(draft());
      final consulted = await repo.updateDetails(
        order.id,
        OrderDetailsDraft(
          walkIn: false,
          consultantId: 'dr1',
          consultationDate: past,
          prescription: prescription,
        ),
      );
      expect(consulted.consultantId, 'dr1');
      expect(consulted.consultationDate, past);
      expect(consulted.prescription?.pd, 62);

      final walkIn = await repo.updateDetails(
        order.id,
        const OrderDetailsDraft(walkIn: true, prescription: prescription),
      );
      expect(walkIn.consultantId, isNull);
      expect(walkIn.consultationDate, isNull);

      expect(
        () => repo.updateDetails(
          'nope',
          const OrderDetailsDraft(walkIn: true, prescription: prescription),
        ),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('addItem merges same product: quantities add, price kept', () async {
      final order = await repo.create(draft());
      final line = await repo.addItem(
        order.id,
        const OrderItemDraft(
          productType: OrderItemType.frame,
          productId: 'f1',
          quantity: 1,
        ),
        1500,
      );
      final merged = await repo.addItem(
        order.id,
        const OrderItemDraft(
          productType: OrderItemType.frame,
          productId: 'f1',
          quantity: 2,
        ),
        1800, // later catalogue price — must NOT overwrite the snapshot
      );
      expect(merged.id, line.id);
      expect(merged.quantity, 3);
      expect(merged.unitPrice, 1500);
      expect((await repo.listItems(order.id)).length, 1);

      final other = await repo.addItem(
        order.id,
        const OrderItemDraft(
          productType: OrderItemType.lens,
          productId: 'f1',
          quantity: 1,
        ),
        800,
      );
      expect(other.id, isNot(line.id));
      expect((await repo.listItems(order.id)).length, 2);
    });

    test('setItemQuantity throws NotFound for another order\'s line', () async {
      final orderA = await repo.create(draft());
      final orderB = await repo.create(draft());
      final line = await repo.addItem(
        orderA.id,
        const OrderItemDraft(
          productType: OrderItemType.frame,
          productId: 'f1',
          quantity: 1,
        ),
        1500,
      );
      expect(
        () => repo.setItemQuantity(orderB.id, line.id, 2),
        throwsA(isA<NotFoundException>()),
      );
      final updated = await repo.setItemQuantity(orderA.id, line.id, 4);
      expect(updated.quantity, 4);
      expect(
        () => repo.setItemQuantity(orderA.id, line.id, 0),
        throwsA(isA<ValidationException>()),
      );
    });

    test('removeItem removes the line', () async {
      final order = await repo.create(draft());
      final line = await repo.addItem(
        order.id,
        const OrderItemDraft(
          productType: OrderItemType.frame,
          productId: 'f1',
          quantity: 1,
        ),
        1500,
      );
      await repo.removeItem(order.id, line.id);
      expect(await repo.listItems(order.id), isEmpty);
    });

    test('updateBilling rejects advance above total - discount', () async {
      final order = await repo.create(draft());
      await repo.addItem(
        order.id,
        const OrderItemDraft(
          productType: OrderItemType.frame,
          productId: 'f1',
          quantity: 1,
        ),
        100,
      );
      expect(
        () => repo.updateBilling(
          order.id,
          const OrderBillingDraft(
            discount: 10,
            advance: 95, // balance after discount is 90
            paymentMethod: 'cash',
          ),
        ),
        throwsA(isA<ValidationException>()),
      );
      final updated = await repo.updateBilling(
        order.id,
        const OrderBillingDraft(
          discount: 10,
          advance: 90,
          paymentMethod: 'cash',
        ),
      );
      expect(updated.discount, 10);
      expect(updated.advance, 90);
      expect(updated.paymentMethod, 'cash');
    });

    test('confirm then any mutation throws ValidationException', () async {
      final order = await repo.create(draft());
      final line = await repo.addItem(
        order.id,
        const OrderItemDraft(
          productType: OrderItemType.frame,
          productId: 'f1',
          quantity: 1,
        ),
        100,
      );
      final confirmed = await repo.confirm(order.id);
      expect(confirmed.status, OrderStatus.confirmed);

      expect(
        () => repo.addItem(
          order.id,
          const OrderItemDraft(
            productType: OrderItemType.lens,
            productId: 'l1',
            quantity: 1,
          ),
          50,
        ),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => repo.setItemQuantity(order.id, line.id, 2),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => repo.updateDetails(
          order.id,
          const OrderDetailsDraft(walkIn: true, prescription: prescription),
        ),
        throwsA(isA<ValidationException>()),
      );
      expect(() => repo.confirm(order.id), throwsA(isA<ValidationException>()));
    });

    test(
      'delete removes a draft with its items; confirmed cannot delete',
      () async {
        final order = await repo.create(draft());
        await repo.addItem(
          order.id,
          const OrderItemDraft(
            productType: OrderItemType.frame,
            productId: 'f1',
            quantity: 1,
          ),
          100,
        );
        await repo.delete(order.id);
        expect(await repo.getById(order.id), isNull);
        expect(await repo.listItems(order.id), isEmpty);

        final confirmed = await repo.create(draft());
        await repo.confirm(confirmed.id);
        expect(
          () => repo.delete(confirmed.id),
          throwsA(isA<ValidationException>()),
        );
        expect(() => repo.delete('nope'), throwsA(isA<NotFoundException>()));
      },
    );
  });
}
