import 'dart:async';

import 'package:app/providers/orders_provider.dart';
import 'package:app/repositories/in_memory_order_repository.dart';
import 'package:app/theme/app_theme.dart';
import 'package:app/widgets/customer_order_timeline.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Widget tests for CustomerOrderTimeline
// (app/lib/widgets/customer_order_timeline.dart). The real
// customerOrdersProvider runs against an InMemoryOrderRepository
// (overridden orderRepositoryProvider), seeded directly through the
// repo instance before the timeline is pumped.
//
// NOTE on itemCount semantics: customerOrdersProvider sets
// itemCount = total quantity across all lines (pieces bought, not
// line count). So one frame line with quantity 2 renders '2 items'
// while its total is ₹3,998 (2 × 1999).
void main() {
  late InMemoryOrderRepository repo;

  setUp(() => repo = InMemoryOrderRepository());

  Future<void> pumpTimeline(
    WidgetTester tester,
    String customerId, {
    InMemoryOrderRepository? repository,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          orderRepositoryProvider.overrideWithValue(repository ?? repo),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: CustomerOrderTimeline(customerId: customerId),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Two c1 orders: ABC-1 older (2026-01-01) with one frame line
  /// qty 2 @ 1999 (₹3,998 total), ABC-2 newer (2026-02-01) with no
  /// lines (0 items, ₹0).
  Future<void> seedTwoOrders() async {
    final older = await repo.create(
      OrderDraft(customerId: 'c1', orderDate: DateTime(2026, 1, 1)),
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
    await repo.create(
      OrderDraft(customerId: 'c1', orderDate: DateTime(2026, 2, 1)),
    );
  }

  testWidgets('customer with no orders sees the empty state', (tester) async {
    await pumpTimeline(tester, 'c1');
    expect(find.text('No orders yet.'), findsOneWidget);
  });

  testWidgets('orders render numbers, summary lines and totals; '
      "other customer's orders stay hidden", (tester) async {
    await seedTwoOrders();
    // A third order belongs to c2 — must not appear in c1's timeline.
    await repo.create(
      OrderDraft(customerId: 'c2', orderDate: DateTime(2026, 1, 15)),
    );

    await pumpTimeline(tester, 'c1');

    expect(find.text('ABC-1'), findsOneWidget);
    expect(find.text('ABC-2'), findsOneWidget);
    expect(find.text('ABC-3'), findsNothing);

    // ABC-1: one line (qty 2 @ 1999) → 2 items, ₹3,998.
    expect(find.text('2026-01-01 · 2 items · ₹3,998'), findsOneWidget);
    // ABC-2: no lines → 0 items, ₹0.
    expect(find.text('2026-02-01 · 0 items · ₹0'), findsOneWidget);
  });

  testWidgets('newest order renders above the older one', (tester) async {
    await seedTwoOrders();
    await pumpTimeline(tester, 'c1');

    final newer = tester.getTopLeft(find.text('ABC-2'));
    final older = tester.getTopLeft(find.text('ABC-1'));
    expect(newer.dy, lessThan(older.dy));
  });

  testWidgets('loading state shows a spinner until the list resolves', (
    tester,
  ) async {
    final slow = _SlowRepo();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [orderRepositoryProvider.overrideWithValue(slow)],
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: CustomerOrderTimeline(customerId: 'c1'),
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
    await throwing.create(
      OrderDraft(customerId: 'c1', orderDate: DateTime(2026, 1, 1)),
    );
    await pumpTimeline(tester, 'c1', repository: throwing);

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
