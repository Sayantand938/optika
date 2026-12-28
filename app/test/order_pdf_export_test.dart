import 'package:app/providers/orders_provider.dart';
import 'package:app/providers/pdf_share_provider.dart';
import 'package:app/repositories/in_memory_order_repository.dart';
import 'package:app/screens/orders_page.dart';
import 'package:app/utils/order_pdf_export.dart';
import 'package:engine/engine.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Tests for the order PDF export (leg 9 of docs/features/
/// flutter_order_port.md): document-data assembly through the
/// providers, and the orders-table kebab wiring (Export PDF on every
/// row, Delete draft-only). The engine's buildOrderPdf bytes are
/// covered by engine/test/order_pdf_test.dart; sharePdf itself cannot
/// run under flutter test (no platform channel) and lands in the
/// service's generic error path.
void main() {
  Order draftOrder({String id = 'o1', OrderStatus status = OrderStatus.draft}) =>
      Order(
        id: id,
        customerId: 'c1',
        orderDate: DateTime(2026, 12, 28),
        status: status,
        priority: 'normal',
        createdAt: DateTime(2026, 12, 28, 10),
        orderPrefix: 'ABC',
        orderSeq: 7,
        discount: 100,
        advance: 500,
        paymentMethod: 'upi',
        notes: 'Handle with care',
        consultantId: 'dr1',
        consultationDate: DateTime(2026, 12, 28),
        prescription: const Prescription(
          odSph: 1.25,
          odCyl: -0.5,
          odAxis: 90,
          osSph: 1.0,
          osCyl: -0.25,
          osAxis: 85,
          pd: 62,
        ),
      );

  final items = [
    const OrderItem(
      id: 'i1',
      orderId: 'o1',
      productType: OrderItemType.frame,
      productId: 'f1',
      quantity: 1,
      unitPrice: 2500,
    ),
    const OrderItem(
      id: 'i2',
      orderId: 'o1',
      productType: OrderItemType.lens,
      productId: 'l1',
      quantity: 2,
      unitPrice: 1500,
    ),
  ];

  ProviderContainer containerWith(InMemoryOrderRepository repo) {
    final c = ProviderContainer(
      overrides: [
        orderRepositoryProvider.overrideWithValue(repo),
        // sharePdf hangs under flutter test (no platform channel) —
        // replace the share step with a fake that fails like a
        // platform without a share sheet.
        pdfShareProvider.overrideWithValue(
          (bytes, filename) async =>
              throw MissingPluginException('no platform channel'),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  /// Pumps a harness that captures a WidgetRef for direct service calls.
  Future<WidgetRef> captureRef(WidgetTester tester, ProviderContainer c) async {
    late WidgetRef captured;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          home: Consumer(
            builder: (context, ref, _) {
              captured = ref;
              return const Scaffold(body: SizedBox());
            },
          ),
        ),
      ),
    );
    return captured;
  }

  group('buildOrderPdfData', () {
    testWidgets('assembles the document data with resolved names', (
      tester,
    ) async {
      final repo = InMemoryOrderRepository(
        seedOrders: [draftOrder()],
        seedItems: items,
      );
      final c = containerWith(repo);
      final ref = await captureRef(tester, c);

      final data = await buildOrderPdfData(ref, 'o1');

      expect(data.shopName, 'Optika');
      expect(data.orderNumber, 'ABC-7');
      expect(data.statusLabel, 'draft');
      expect(data.priorityLabel, 'normal');
      // Resolved through the mock providers (c1, dr1, f1, l1).
      expect(data.customerName, 'Mr. Rajesh Kumar');
      expect(data.customerPhone, '+91 98765 43210');
      expect(data.consultantName, 'Dr. Vikram Singh');
      expect(data.consultationDate, DateTime(2026, 12, 28));
      expect(data.prescription, isNotNull);
      expect(data.lines, hasLength(2));
      expect(data.lines[0].description, 'frame — Titan TT-1024');
      expect(data.lines[0].lineTotal, 2500);
      expect(data.lines[1].description, 'lens — Essilor ES-2000');
      expect(data.lines[1].lineTotal, 3000);
      expect(data.discount, 100);
      expect(data.advance, 500);
      expect(data.paymentMethod, 'upi');
      expect(data.notes, 'Handle with care');
    });

    testWidgets('falls back to the raw product id when unresolvable', (
      tester,
    ) async {
      final repo = InMemoryOrderRepository(
        seedOrders: [draftOrder()],
        seedItems: [
          const OrderItem(
            id: 'i9',
            orderId: 'o1',
            productType: OrderItemType.frame,
            productId: 'ghost-frame',
            quantity: 1,
            unitPrice: 999,
          ),
        ],
      );
      final c = containerWith(repo);
      final ref = await captureRef(tester, c);

      final data = await buildOrderPdfData(ref, 'o1');
      expect(data.lines[0].description, contains('ghost-frame'));
    });

    testWidgets('throws NotFoundException for a missing order', (
      tester,
    ) async {
      final c = containerWith(InMemoryOrderRepository());
      final ref = await captureRef(tester, c);

      await expectLater(
        buildOrderPdfData(ref, 'nope'),
        throwsA(isA<NotFoundException>()),
      );
    });
  });

  group('orders table kebab wiring', () {
    testWidgets('draft row kebab offers Export PDF and Delete', (
      tester,
    ) async {
      final repo = InMemoryOrderRepository(seedOrders: [draftOrder()]);
      final c = containerWith(repo);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            home: Scaffold(body: OrdersPage(onNewOrder: () {})),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('More actions').first);
      await tester.pumpAndSettle();
      expect(find.text('Export PDF'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('confirmed row kebab offers Export PDF but not Delete', (
      tester,
    ) async {
      final repo = InMemoryOrderRepository(
        seedOrders: [draftOrder(status: OrderStatus.confirmed)],
      );
      final c = containerWith(repo);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            home: Scaffold(body: OrdersPage(onNewOrder: () {})),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('More actions').first);
      await tester.pumpAndSettle();
      expect(find.text('Export PDF'), findsOneWidget);
      expect(find.text('Delete'), findsNothing);
    });

    testWidgets('tapping Export PDF runs the flow to the share step', (
      tester,
    ) async {
      final repo = InMemoryOrderRepository(
        seedOrders: [draftOrder()],
        seedItems: items,
      );
      final c = containerWith(repo);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            home: Scaffold(body: OrdersPage(onNewOrder: () {})),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('More actions').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Export PDF'));
      await tester.pumpAndSettle();

      // sharePdf has no platform channel under flutter test, so the
      // service's generic error path shows this SnackBar — proving the
      // tap reached the export flow end to end.
      expect(
        find.text('Could not export the PDF on this device'),
        findsOneWidget,
      );
    });
  });
}
