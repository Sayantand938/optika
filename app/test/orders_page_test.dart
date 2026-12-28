import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app/providers/customers_provider.dart';
import 'package:app/providers/orders_provider.dart';
import 'package:app/repositories/in_memory_order_repository.dart';
import 'package:app/screens/orders_page.dart';
import 'package:app/theme/app_theme.dart';

// Widget tests for the Flutter port of web/src/components/OrdersPage.tsx
// (app/lib/screens/orders_page.dart). ProviderScope overrides seed the
// orders/customers providers with AsyncData and back the delete flow
// with an InMemoryOrderRepository holding the same orders.
void main() {
  final customer = Customer(
    id: 'c1',
    salutation: 'Mr.',
    firstName: 'Rajesh',
    lastName: 'Kumar',
    gender: 'Male',
    ageGroup: 'Adult',
    phone1: '+91 90000 00000',
  );
  // ABC-1: draft, urgent, belongs to the seeded customer.
  final draft = Order(
    id: 'o1',
    customerId: 'c1',
    orderDate: DateTime(2025, 1, 15),
    status: OrderStatus.draft,
    priority: 'urgent',
    createdAt: DateTime(2025, 1, 15),
    orderPrefix: 'ABC',
    orderSeq: 1,
    discount: 0,
    advance: 0,
    paymentMethod: null,
  );
  // ABC-2: confirmed, normal, unknown customer (name join falls back
  // to an em-dash, so a customer-name search does not match it).
  final confirmed = Order(
    id: 'o2',
    customerId: 'c2',
    orderDate: DateTime(2025, 2, 20),
    status: OrderStatus.confirmed,
    priority: 'normal',
    createdAt: DateTime(2025, 2, 20),
    orderPrefix: 'ABC',
    orderSeq: 2,
    discount: 0,
    advance: 0,
    paymentMethod: null,
  );
  final seedOrders = [draft, confirmed];

  Future<void> pumpOrdersPage(
    WidgetTester tester, {
    VoidCallback? onNewOrder,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          orderRepositoryProvider.overrideWith(
            (ref) => InMemoryOrderRepository(seedOrders: seedOrders),
          ),
          ordersProvider.overrideWith(() => _SeedOrdersNotifier(seedOrders)),
          customersProvider.overrideWith(
            () => _SeedCustomersNotifier([customer]),
          ),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: OrdersPage(onNewOrder: onNewOrder ?? () {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Orders page shows title, count, and joined customer name', (
    WidgetTester tester,
  ) async {
    await pumpOrdersPage(tester);

    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('2 of 2 orders'), findsOneWidget);
    expect(find.text('ABC-1'), findsOneWidget);
    expect(find.text('ABC-2'), findsOneWidget);
    expect(find.text('Rajesh Kumar'), findsOneWidget); // name join
  });

  testWidgets('Search by order number narrows the list', (
    WidgetTester tester,
  ) async {
    await pumpOrdersPage(tester);

    await tester.enterText(find.byType(TextField), 'ABC-1');
    await tester.pumpAndSettle();

    expect(find.text('1 of 2 orders'), findsOneWidget);
    // The query text also lives in the search field, so ABC-1 matches
    // twice (table cell + TextField); ABC-2 is fully gone.
    expect(find.text('ABC-1'), findsWidgets);
    expect(find.text('ABC-2'), findsNothing);
  });

  testWidgets('Search by customer name narrows the list', (
    WidgetTester tester,
  ) async {
    await pumpOrdersPage(tester);

    await tester.enterText(find.byType(TextField), 'rajesh');
    await tester.pumpAndSettle();

    expect(find.text('1 of 2 orders'), findsOneWidget);
    expect(find.text('ABC-1'), findsOneWidget);
    expect(find.text('ABC-2'), findsNothing);
  });

  testWidgets('Draft kebab delete removes the order and updates count', (
    WidgetTester tester,
  ) async {
    await pumpOrdersPage(tester);

    // Both rows expose a kebab now (Export PDF on all orders, Delete
    // on drafts) — the draft ABC-1 is the first row.
    expect(find.byTooltip('More actions'), findsNWidgets(2));

    await tester.tap(find.byTooltip('More actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('1 of 1 orders'), findsOneWidget);
    expect(find.text('ABC-1'), findsNothing);
    expect(find.text('ABC-2'), findsOneWidget);
  });

  testWidgets('Confirmed row kebab offers Export PDF but not Delete', (
    WidgetTester tester,
  ) async {
    await pumpOrdersPage(tester);

    // Both rows expose a kebab; the confirmed ABC-2 is the last row.
    expect(find.byTooltip('More actions'), findsNWidgets(2));

    await tester.tap(find.byTooltip('More actions').last);
    await tester.pumpAndSettle();
    expect(find.text('Export PDF'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('New order AddButton fires onNewOrder', (
    WidgetTester tester,
  ) async {
    var fired = false;
    await pumpOrdersPage(tester, onNewOrder: () => fired = true);

    await tester.tap(find.byTooltip('New order'));
    await tester.pumpAndSettle();

    expect(fired, isTrue);
  });
}

/// OrdersNotifier stub whose build() serves the seeded orders directly;
/// refresh() still reloads through the overridden orderRepositoryProvider.
class _SeedOrdersNotifier extends OrdersNotifier {
  _SeedOrdersNotifier(this.seed);
  final List<Order> seed;

  @override
  Future<List<Order>> build() async => seed;
}

/// CustomersNotifier stub serving the seeded customer list.
class _SeedCustomersNotifier extends CustomersNotifier {
  _SeedCustomersNotifier(this.seed);
  final List<Customer> seed;

  @override
  Future<List<Customer>> build() async => seed;
}
