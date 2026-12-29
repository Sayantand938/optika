import 'package:engine/engine.dart';
import 'package:test/test.dart';

import 'fake_order_repository.dart';
import 'fixtures.dart';

void main() {
  final today = DateTime.now();
  final todayOnly = DateTime(today.year, today.month, today.day);

  late FakeOrderRepository repo;
  setUp(() => repo = FakeOrderRepository());

  Future<Order> createDraft() => repo.create(
        OrderDraft(customerId: 'c1', orderDate: todayOnly),
      );

  test('addItem snapshots the unit price and lists the line', () async {
    final order = await createDraft();
    await repo.addItem(order.id, frameDraft, 1999);
    final items = await repo.listItems(order.id);
    expect(items.length, 1);
    expect(items.first.unitPrice, 1999);
    expect(items.first.quantity, 1);
    expect(items.first.lineTotal, 1999);
    expect(items.first.frame?.brandName, 'Titan');
    expect(items.first.frame?.notes, frameSnapshot.notes);
    expect(items.first.productId, isNull);
  });

  test('re-adding the same lens merges quantities, keeps the price',
      () async {
    final order = await createDraft();
    final first = await repo.addItem(order.id, lensDraft, 1500);
    final merged = await repo.addItem(order.id, lensDraft, 9999);
    expect(merged.id, first.id);
    expect(merged.quantity, 2);
    expect(merged.unitPrice, 1500); // original snapshot kept
    expect(await repo.listItems(order.id), hasLength(1));
  });

  test('same lens with a different snapshot does NOT merge', () async {
    final order = await createDraft();
    final first = await repo.addItem(order.id, lensDraft, 1500);
    final second = await repo.addItem(order.id, lensDraftCustomized, 1200);
    expect(second.id, isNot(first.id));
    final items = await repo.listItems(order.id);
    expect(items, hasLength(2));
    expect(items[1].lens?.offerPrice, 1200);
  });

  test('frame lines never merge — each add creates its own line', () async {
    final order = await createDraft();
    final first = await repo.addItem(order.id, frameDraft, 1999);
    final second = await repo.addItem(order.id, frameDraft, 1999);
    expect(second.id, isNot(first.id));
    expect(await repo.listItems(order.id), hasLength(2));
  });

  test('different products stay separate lines', () async {
    final order = await createDraft();
    await repo.addItem(order.id, frameDraft, 1999);
    await repo.addItem(order.id, lensDraft, 1500);
    await repo.addItem(
      order.id,
      const OrderItemDraft(
        productType: OrderItemType.lens,
        productId: 'l2',
        lens: lensSnapshot,
        quantity: 1,
      ),
      100,
    );
    expect(await repo.listItems(order.id), hasLength(3));
  });

  test('addItem rejects a missing order', () {
    expect(
      () => repo.addItem('nope', frameDraft, 100),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('addItem rejects a negative unit price', () async {
    final order = await createDraft();
    expect(
      () => repo.addItem(order.id, frameDraft, -1),
      throwsA(isA<ValidationException>()),
    );
  });

  test('setItemQuantity sets an absolute quantity', () async {
    final order = await createDraft();
    final line = await repo.addItem(order.id, frameDraft, 1999);
    final updated = await repo.setItemQuantity(order.id, line.id, 4);
    expect(updated.quantity, 4);
    expect(updated.unitPrice, 1999);
    expect(updated.frame?.brandName, 'Titan');
  });

  test('setItemQuantity rejects quantity below 1 and unknown lines',
      () async {
    final order = await createDraft();
    final line = await repo.addItem(order.id, frameDraft, 1999);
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
    final line = await repo.addItem(order.id, frameDraft, 1999);
    await repo.removeItem(order.id, line.id);
    expect(await repo.listItems(order.id), isEmpty);
    expect(
      () => repo.removeItem(order.id, line.id),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('item mutations are rejected once the order is confirmed', () async {
    final order = await createDraft();
    final line = await repo.addItem(order.id, frameDraft, 1999);
    await repo.confirm(order.id);
    expect(
      () => repo.addItem(order.id, lensDraft, 100),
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
}
