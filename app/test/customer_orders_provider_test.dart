import 'package:app/providers/customer_orders_provider.dart';
import 'package:app/providers/orders_provider.dart';
import 'package:app/repositories/in_memory_order_repository.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;
  late InMemoryOrderRepository repo;

  setUp(() {
    repo = InMemoryOrderRepository();
    container = ProviderContainer(
      overrides: [orderRepositoryProvider.overrideWithValue(repo)],
    );
  });

  tearDown(() => container.dispose());

  Future<Order> createOrder(
    String customerId, {
    DateTime? date,
    String prefix = 'ABC',
  }) => repo.create(
    OrderDraft(
      customerId: customerId,
      orderDate: date ?? DateTime(2026, 1, 1),
      orderPrefix: prefix,
    ),
  );

  test('filters to the requested customer only', () async {
    await createOrder('c1');
    await createOrder('c2');
    final entries = await container.read(customerOrdersProvider('c1').future);
    expect(entries, hasLength(1));
    expect(entries.single.order.customerId, 'c1');
  });

  test('no orders for the customer yields an empty list', () async {
    await createOrder('c2');
    final entries = await container.read(customerOrdersProvider('c1').future);
    expect(entries, isEmpty);
  });

  test('computes item count and total from the order lines', () async {
    final order = await createOrder('c1');
    await repo.addItem(
      order.id,
      OrderItemDraft(
        productType: OrderItemType.frame,
        productId: 'f1',
        quantity: 2,
      ),
      1999,
    );
    await repo.addItem(
      order.id,
      OrderItemDraft(
        productType: OrderItemType.lens,
        productId: 'l1',
        quantity: 1,
      ),
      5200,
    );
    final entries = await container.read(customerOrdersProvider('c1').future);
    // Total quantity across lines: 2 frames + 1 lens = 3 items.
    expect(entries.single.itemCount, 3);
    expect(entries.single.total, 2 * 1999 + 5200);
  });

  test('sorts newest first by order date, then creation time', () async {
    final older = await createOrder('c1', date: DateTime(2026, 1, 1));
    final newer = await createOrder('c1', date: DateTime(2026, 2, 1));
    final entries = await container.read(customerOrdersProvider('c1').future);
    expect(entries.map((e) => e.order.id), [newer.id, older.id]);
  });

  test('same-date orders tie-break by creation time, newest first', () async {
    final first = await createOrder('c1');
    final second = await createOrder('c1');
    final entries = await container.read(customerOrdersProvider('c1').future);
    expect(entries.map((e) => e.order.id), [second.id, first.id]);
  });

  test('an order without lines shows zero count and total', () async {
    await createOrder('c1');
    final entries = await container.read(customerOrdersProvider('c1').future);
    expect(entries.single.itemCount, 0);
    expect(entries.single.total, 0);
  });
}
