import 'dart:async';

import 'package:app/providers/customers_provider.dart';
import 'package:app/providers/orders_provider.dart';
import 'package:app/repositories/in_memory_customer_repository.dart';
import 'package:app/repositories/in_memory_order_repository.dart';
import 'package:app/theme/app_theme.dart';
import 'package:app/widgets/consultant_order_timeline.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Widget tests for ConsultantOrderTimeline
// (app/lib/widgets/consultant_order_timeline.dart) — the consultant
// mirror of Session B's CustomerOrderTimeline tests. The real
// consultantOrdersProvider runs against in-memory repositories
// (overridden providers), seeded directly through the repo instances
// before the timeline is pumped.
//
// NOTE on itemCount semantics: consultantOrdersProvider sets
// itemCount = total quantity across all lines (pieces, not line
// count). So one frame line with quantity 2 renders '2 items'.
void main() {
  late InMemoryOrderRepository repo;
  late InMemoryCustomerRepository customerRepo;

  setUp(() {
    repo = InMemoryOrderRepository();
    customerRepo = InMemoryCustomerRepository();
  });

  Future<void> pumpTimeline(
    WidgetTester tester,
    String consultantId, {
    InMemoryOrderRepository? repository,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          orderRepositoryProvider.overrideWithValue(repository ?? repo),
          customerRepositoryProvider.overrideWithValue(customerRepo),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: ConsultantOrderTimeline(consultantId: consultantId),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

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

  Future<Order> createOrder(
    String customerId, {
    String? consultantId,
    DateTime? date,
    InMemoryOrderRepository? repository,
  }) async {
    final r = repository ?? repo;
    final order = await r.create(
      OrderDraft(
        customerId: customerId,
        orderDate: date ?? DateTime(2026, 1, 1),
      ),
    );
    if (consultantId == null) return order;
    return r.updateDetails(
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

  /// Two dr1 orders for one customer: ABC-1 older (2026-01-01) with
  /// one frame line qty 2 @ 1999 (₹3,998 total), ABC-2 newer
  /// (2026-02-01) with no lines (0 items, ₹0).
  Future<void> seedTwoOrders(String customerId) async {
    final older = await createOrder(
      customerId,
      consultantId: 'dr1',
      date: DateTime(2026, 1, 1),
    );
    await repo.addItem(
      older.id,
      const OrderItemDraft(
        productType: OrderItemType.frame,
        productId: 'f1',
        quantity: 2,
      ),
      1999,
    );
    await createOrder(
      customerId,
      consultantId: 'dr1',
      date: DateTime(2026, 2, 1),
    );
  }

  testWidgets('consultant with no orders sees the empty state',
      (tester) async {
    await pumpTimeline(tester, 'dr1');
    expect(find.text('No orders yet.'), findsOneWidget);
  });

  testWidgets('orders render numbers, summary lines and totals; '
      'other consultants and consultant-less orders stay hidden',
      (tester) async {
    final customer = await createCustomer('Rajesh');
    await seedTwoOrders(customer.id);
    // A third order belongs to dr2 — must not appear in dr1's timeline.
    await createOrder(
      customer.id,
      consultantId: 'dr2',
      date: DateTime(2026, 1, 15),
    );
    // A fourth has no consultant (walk-in) — also hidden.
    await createOrder(customer.id, date: DateTime(2026, 1, 20));

    await pumpTimeline(tester, 'dr1');

    expect(find.text('ABC-1'), findsOneWidget);
    expect(find.text('ABC-2'), findsOneWidget);
    expect(find.text('ABC-3'), findsNothing);
    expect(find.text('ABC-4'), findsNothing);

    // ABC-1: one line (qty 2 @ 1999) → 2 items, ₹3,998.
    expect(
      find.text('Mr. Rajesh Kumar · 2026-01-01 · 2 items · ₹3,998'),
      findsOneWidget,
    );
    // ABC-2: no lines → 0 items, ₹0.
    expect(
      find.text('Mr. Rajesh Kumar · 2026-02-01 · 0 items · ₹0'),
      findsOneWidget,
    );
  });

  testWidgets('newest order renders above the older one', (tester) async {
    final customer = await createCustomer('Rajesh');
    await seedTwoOrders(customer.id);
    await pumpTimeline(tester, 'dr1');

    final newer = tester.getTopLeft(find.text('ABC-2'));
    final older = tester.getTopLeft(find.text('ABC-1'));
    expect(newer.dy, lessThan(older.dy));
  });

  testWidgets('loading state shows a spinner until the list resolves',
      (tester) async {
    final slow = _SlowRepo();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          orderRepositoryProvider.overrideWithValue(slow),
          customerRepositoryProvider.overrideWithValue(customerRepo),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: ConsultantOrderTimeline(consultantId: 'dr1'),
            ),
          ),
        ),
      ),
    );
    // list() has not completed → still loading.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    slow.completer.complete([]);
    await tester.pumpAndSettle();
    expect(find.text('No orders yet.'), findsOneWidget);
  });

  testWidgets('load failure shows the clean error message', (tester) async {
    final throwing = _ThrowingRepo();
    final customer = await createCustomer('Rajesh');
    // The order must carry dr1 so listItems (the throwing method) is
    // actually reached for it.
    await createOrder(
      customer.id,
      consultantId: 'dr1',
      repository: throwing,
    );
    await pumpTimeline(tester, 'dr1', repository: throwing);

    expect(find.text('Failed to load the order history'), findsOneWidget);
  });
}

/// Repo whose list() never completes until the test says so — drives
/// the loading state deterministically.
class _SlowRepo extends InMemoryOrderRepository {
  final completer = Completer<List<Order>>();

  @override
  Future<List<Order>> list() => completer.future;
}

/// Repo whose listItems() always fails — drives the error state (the
/// order list itself loads fine, so the failure comes from the lines).
class _ThrowingRepo extends InMemoryOrderRepository {
  @override
  Future<List<OrderItem>> listItems(String orderId) async {
    throw Exception('boom');
  }
}
