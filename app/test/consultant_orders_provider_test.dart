import 'package:app/providers/consultant_orders_provider.dart';
import 'package:app/providers/customers_provider.dart';
import 'package:app/providers/orders_provider.dart';
import 'package:app/repositories/in_memory_customer_repository.dart';
import 'package:app/repositories/in_memory_order_repository.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Tests for consultantOrdersProvider
// (app/lib/providers/consultant_orders_provider.dart) — the consultant
// mirror of Session B's customerOrdersProvider tests. Customers are
// created through the in-memory customer repository (ids are uuids),
// orders through the in-memory order repository, with the consultant
// attached via the step-2 updateDetails call.
void main() {
  late ProviderContainer container;
  late InMemoryOrderRepository repo;
  late InMemoryCustomerRepository customerRepo;

  setUp(() {
    repo = InMemoryOrderRepository();
    customerRepo = InMemoryCustomerRepository();
    container = ProviderContainer(
      overrides: [
        orderRepositoryProvider.overrideWithValue(repo),
        customerRepositoryProvider.overrideWithValue(customerRepo),
      ],
    );
  });

  tearDown(() => container.dispose());

  Future<Customer> createCustomer(String firstName) => customerRepo.create(
        CustomerDraft(
          salutation: 'Mr.',
          firstName: firstName,
          lastName: 'Kumar',
          gender: 'Male',
          ageGroup: 'Adult',
          phone1: '+91 90000 00000',
        ),
      );

  /// Creates an order for [customerId]; when [consultantId] is given
  /// the consultant is attached through the step-2 details update
  /// (orders without it — walk-ins, step-1 drafts — keep it null).
  Future<Order> createOrder(
    String customerId, {
    String? consultantId,
    DateTime? date,
  }) async {
    final order = await repo.create(
      OrderDraft(
        customerId: customerId,
        orderDate: date ?? DateTime(2026, 1, 1),
      ),
    );
    if (consultantId == null) return order;
    return repo.updateDetails(
      order.id,
      OrderDetailsDraft(
        walkIn: false,
        consultantId: consultantId,
        consultationDate: date ?? DateTime(2026, 1, 1),
        prescription: const PrescriptionDraft(
          odSph: -1.0,
          odCyl: -0.5,
          odAxis: 90,
          osSph: -1.25,
          osCyl: -0.75,
          osAxis: 85,
          pd: 62,
        ),
      ),
    );
  }

  test('filters to the requested consultant only', () async {
    final customer = await createCustomer('Rajesh');
    await createOrder(customer.id, consultantId: 'dr1');
    await createOrder(customer.id, consultantId: 'dr2');
    final entries =
        await container.read(consultantOrdersProvider('dr1').future);
    expect(entries, hasLength(1));
    expect(entries.single.order.consultantId, 'dr1');
  });

  test('no orders for the consultant yields an empty list', () async {
    final customer = await createCustomer('Rajesh');
    await createOrder(customer.id, consultantId: 'dr2');
    final entries =
        await container.read(consultantOrdersProvider('dr1').future);
    expect(entries, isEmpty);
  });

  test('orders without a consultant never match', () async {
    final customer = await createCustomer('Rajesh');
    await createOrder(customer.id);
    final entries =
        await container.read(consultantOrdersProvider('dr1').future);
    expect(entries, isEmpty);
  });

  test('computes item count and total from the order lines', () async {
    final customer = await createCustomer('Rajesh');
    final order = await createOrder(customer.id, consultantId: 'dr1');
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
    final entries =
        await container.read(consultantOrdersProvider('dr1').future);
    // Total quantity across lines: 2 frames + 1 lens = 3 items.
    expect(entries.single.itemCount, 3);
    expect(entries.single.total, 2 * 1999 + 5200);
  });

  test('sorts newest first by order date, then creation time', () async {
    final customer = await createCustomer('Rajesh');
    final older = await createOrder(
      customer.id,
      consultantId: 'dr1',
      date: DateTime(2026, 1, 1),
    );
    final newer = await createOrder(
      customer.id,
      consultantId: 'dr1',
      date: DateTime(2026, 2, 1),
    );
    final entries =
        await container.read(consultantOrdersProvider('dr1').future);
    expect(entries.map((e) => e.order.id), [newer.id, older.id]);
  });

  test('same-date orders tie-break by creation time, newest first',
      () async {
    final customer = await createCustomer('Rajesh');
    final first = await createOrder(customer.id, consultantId: 'dr1');
    final second = await createOrder(customer.id, consultantId: 'dr1');
    final entries =
        await container.read(consultantOrdersProvider('dr1').future);
    expect(entries.map((e) => e.order.id), [second.id, first.id]);
  });

  test('an order without lines shows zero count and total', () async {
    final customer = await createCustomer('Rajesh');
    await createOrder(customer.id, consultantId: 'dr1');
    final entries =
        await container.read(consultantOrdersProvider('dr1').future);
    expect(entries.single.itemCount, 0);
    expect(entries.single.total, 0);
  });

  test('resolves the customer display name', () async {
    final customer = await createCustomer('Rajesh');
    await createOrder(customer.id, consultantId: 'dr1');
    final entries =
        await container.read(consultantOrdersProvider('dr1').future);
    expect(entries.single.customerName, 'Mr. Rajesh Kumar');
  });

  test('an unknown customer id falls back to a placeholder', () async {
    await createOrder('ghost-customer', consultantId: 'dr1');
    final entries =
        await container.read(consultantOrdersProvider('dr1').future);
    expect(entries.single.customerName, 'Unknown customer');
  });
}
