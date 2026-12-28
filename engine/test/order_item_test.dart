import 'package:engine/engine.dart';
import 'package:test/test.dart';

import 'fake_order_repository.dart';

void main() {
  final today = DateTime.now();
  final todayOnly = DateTime(today.year, today.month, today.day);

  late FakeOrderRepository repo;
  setUp(() => repo = FakeOrderRepository());

  Future<Order> createDraft() => repo.create(
        OrderDraft(customerId: 'c1', orderDate: todayOnly),
      );

  group('OrderItemType', () {
    test('fromLabel parses known labels', () {
      expect(OrderItemType.fromLabel('frame'), OrderItemType.frame);
      expect(OrderItemType.fromLabel('lens'), OrderItemType.lens);
    });

    test('fromLabel rejects unknown labels', () {
      expect(
        () => OrderItemType.fromLabel('contact'),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('OrderItemDraft.validate', () {
    test('accepts a valid draft', () {
      const draft = OrderItemDraft(
        productType: OrderItemType.frame,
        productId: 'f1',
        quantity: 2,
      );
      expect(draft.validate, returnsNormally);
    });

    test('rejects an empty productId', () {
      const draft = OrderItemDraft(
        productType: OrderItemType.lens,
        productId: '  ',
        quantity: 1,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });

    test('rejects quantity below 1', () {
      const draft = OrderItemDraft(
        productType: OrderItemType.frame,
        productId: 'f1',
        quantity: 0,
      );
      expect(draft.validate, throwsA(isA<ValidationException>()));
    });
  });

  test('OrderItem.lineTotal is unitPrice x quantity', () {
    const item = OrderItem(
      id: 'i1',
      orderId: 'o1',
      productType: OrderItemType.lens,
      productId: 'l1',
      quantity: 3,
      unitPrice: 499.5,
    );
    expect(item.lineTotal, 1498.5);
  });

  group('OrderRepository items', () {
    test('addItem snapshots the unit price and lists the line', () async {
      final order = await createDraft();
      await repo.addItem(
        order.id,
        const OrderItemDraft(
          productType: OrderItemType.frame,
          productId: 'f1',
          quantity: 1,
        ),
        2999,
      );
      final items = await repo.listItems(order.id);
      expect(items.length, 1);
      expect(items.first.unitPrice, 2999);
      expect(items.first.quantity, 1);
      expect(items.first.lineTotal, 2999);
    });

    test('re-adding the same product merges quantities, keeps the price',
        () async {
      final order = await createDraft();
      const draft = OrderItemDraft(
        productType: OrderItemType.lens,
        productId: 'l1',
        quantity: 1,
      );
      final first = await repo.addItem(order.id, draft, 1500);
      final merged = await repo.addItem(order.id, draft, 9999);
      expect(merged.id, first.id);
      expect(merged.quantity, 2);
      expect(merged.unitPrice, 1500); // original snapshot kept
      expect(await repo.listItems(order.id), hasLength(1));
    });

    test('different products stay separate lines', () async {
      final order = await createDraft();
      await repo.addItem(
        order.id,
        const OrderItemDraft(
          productType: OrderItemType.frame,
          productId: 'f1',
          quantity: 1,
        ),
        2999,
      );
      await repo.addItem(
        order.id,
        const OrderItemDraft(
          productType: OrderItemType.lens,
          productId: 'l1',
          quantity: 1,
        ),
        1500,
      );
      // same product id, other type -> separate line
      await repo.addItem(
        order.id,
        const OrderItemDraft(
          productType: OrderItemType.lens,
          productId: 'f1',
          quantity: 1,
        ),
        100,
      );
      expect(await repo.listItems(order.id), hasLength(3));
    });

    test('addItem rejects a missing order', () async {
      expect(
        () => repo.addItem(
          'nope',
          const OrderItemDraft(
            productType: OrderItemType.frame,
            productId: 'f1',
            quantity: 1,
          ),
          100,
        ),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('addItem rejects a negative unit price', () async {
      final order = await createDraft();
      expect(
        () => repo.addItem(
          order.id,
          const OrderItemDraft(
            productType: OrderItemType.frame,
            productId: 'f1',
            quantity: 1,
          ),
          -1,
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test('setItemQuantity sets an absolute quantity', () async {
      final order = await createDraft();
      final line = await repo.addItem(
        order.id,
        const OrderItemDraft(
          productType: OrderItemType.frame,
          productId: 'f1',
          quantity: 1,
        ),
        2999,
      );
      final updated = await repo.setItemQuantity(order.id, line.id, 4);
      expect(updated.quantity, 4);
      expect(updated.unitPrice, 2999);
    });

    test('setItemQuantity rejects quantity below 1 and unknown lines',
        () async {
      final order = await createDraft();
      final line = await repo.addItem(
        order.id,
        const OrderItemDraft(
          productType: OrderItemType.frame,
          productId: 'f1',
          quantity: 1,
        ),
        2999,
      );
      expect(
        () => repo.setItemQuantity(order.id, line.id, 0),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => repo.setItemQuantity(order.id, 'nope', 2),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('removeItem deletes the line', () async {
      final order = await createDraft();
      final line = await repo.addItem(
        order.id,
        const OrderItemDraft(
          productType: OrderItemType.frame,
          productId: 'f1',
          quantity: 1,
        ),
        2999,
      );
      await repo.removeItem(order.id, line.id);
      expect(await repo.listItems(order.id), isEmpty);
      expect(
        () => repo.removeItem(order.id, line.id),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('item mutations are rejected once the order is confirmed',
        () async {
      final order = await createDraft();
      final line = await repo.addItem(
        order.id,
        const OrderItemDraft(
          productType: OrderItemType.frame,
          productId: 'f1',
          quantity: 1,
        ),
        2999,
      );
      await repo.confirm(order.id);
      const draft = OrderItemDraft(
        productType: OrderItemType.lens,
        productId: 'l1',
        quantity: 1,
      );
      expect(
        () => repo.addItem(order.id, draft, 100),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => repo.setItemQuantity(order.id, line.id, 2),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => repo.removeItem(order.id, line.id),
        throwsA(isA<ValidationException>()),
      );
    });
  });
}
