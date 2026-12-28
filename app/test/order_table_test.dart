import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app/screens/order_table.dart';
import 'package:app/theme/app_theme.dart';
import 'package:engine/engine.dart';

Order _order({
  required String id,
  required OrderStatus status,
  String priority = 'normal',
  int seq = 1,
}) {
  return Order(
    id: id,
    customerId: 'cust-$id',
    orderDate: DateTime(2025, 1, 15),
    status: status,
    priority: priority,
    createdAt: DateTime(2025, 1, 15),
    orderPrefix: 'ABC',
    orderSeq: seq,
    discount: 0,
    advance: 0,
    paymentMethod: null,
  );
}

Widget _wrap(OrderTable table) {
  return MaterialApp(theme: buildAppTheme(), home: Scaffold(body: table));
}

void main() {
  testWidgets('Empty orders render the empty-state message', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        OrderTable(orders: const [], customerName: (id) => id, onDelete: (_) {}),
      ),
    );

    expect(
      find.text('No orders yet — create one with "New order"'),
      findsOneWidget,
    );
  });

  testWidgets('Expanded width renders the desktop table rows', (
    WidgetTester tester,
  ) async {
    // Default test surface is 800px wide: expanded layout.
    await tester.pumpWidget(
      _wrap(
        OrderTable(
          orders: [
            _order(id: 'o1', status: OrderStatus.draft),
            _order(id: 'o2', status: OrderStatus.confirmed, seq: 2),
          ],
          customerName: (id) => 'Customer $id',
          onDelete: (_) {},
        ),
      ),
    );

    expect(find.text('Order ID'), findsOneWidget); // table header
    expect(find.text('ABC-1'), findsOneWidget); // order number
    expect(find.text('Customer cust-o1'), findsOneWidget);
    expect(find.text('2025-01-15'), findsWidgets); // dateOnly, both rows
    expect(find.text('draft'), findsOneWidget); // status pill
    expect(find.text('confirmed'), findsOneWidget);
  });

  testWidgets('Draft row kebab deletes with the order id', (
    WidgetTester tester,
  ) async {
    String? deletedId;
    await tester.pumpWidget(
      _wrap(
        OrderTable(
          orders: [_order(id: 'o1', status: OrderStatus.draft)],
          customerName: (id) => id,
          onDelete: (id) => deletedId = id,
        ),
      ),
    );

    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(deletedId, 'o1');
  });

  testWidgets('Confirmed row exposes no kebab', (WidgetTester tester) async {
    await tester.pumpWidget(
      _wrap(
        OrderTable(
          orders: [_order(id: 'o1', status: OrderStatus.confirmed)],
          customerName: (id) => id,
          onDelete: (_) {},
        ),
      ),
    );

    expect(find.byTooltip('More actions'), findsNothing);
    expect(find.text('—'), findsOneWidget); // placeholder cell
  });

  testWidgets('Compact width renders the card layout', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _wrap(
        OrderTable(
          orders: [_order(id: 'o1', status: OrderStatus.draft)],
          customerName: (id) => 'Customer $id',
          onDelete: (_) {},
        ),
      ),
    );

    expect(find.text('Order ID'), findsNothing); // no table header
    expect(find.text('ABC-1'), findsOneWidget); // card title
    expect(find.text('Customer cust-o1'), findsOneWidget);
    expect(find.text('2025-01-15'), findsOneWidget);
    expect(find.byTooltip('More actions'), findsOneWidget); // draft kebab
  });

  testWidgets('Urgent priority pill is visible on an urgent order', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        OrderTable(
          orders: [
            _order(id: 'o1', status: OrderStatus.confirmed, priority: 'urgent'),
          ],
          customerName: (id) => id,
          onDelete: (_) {},
        ),
      ),
    );

    expect(find.text('urgent'), findsOneWidget);
    expect(find.text('confirmed'), findsOneWidget);
  });
}
