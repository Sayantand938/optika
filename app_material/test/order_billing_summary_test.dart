import 'package:app_material/providers/orders_provider.dart';
import 'package:app_material/theme/app_theme.dart';
import 'package:app_material/widgets/app_shell.dart';
import 'package:app_material/widgets/premium_bottom_nav.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_loader.dart';

/// Wizard steps 4-5 tests — billing (items total, discount, advance,
/// payment method, live balance due) and the summary + Save Order
/// confirm (draft → confirmed through the engine contract).
void main() {
  setUpAll(loadInterFont);
  late ProviderContainer container;

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  Future<void> pump(WidgetTester tester) async {
    // Tall viewport: every step's lazy ListView builds fully.
    tester.view.physicalSize = const Size(400, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          title: 'Optika',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(oledLightScheme()),
          darkTheme: buildAppTheme(oledDarkScheme()),
          home: const AppShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder customerField() => find.widgetWithText(TextField, 'Customer');

  /// Walks the wizard to step 4 with one frame line on the draft
  /// (Titan TT-9999, offer price 2500 → items total ₹2,500).
  Future<void> walkToBilling(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(PremiumBottomNav),
        matching: find.text('Orders'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('New order'));
    await tester.pumpAndSettle();

    // Step 1: pick a customer, Next (draft ABC-1 is created).
    await tester.tap(customerField());
    await tester.pumpAndSettle();
    await tester.enterText(customerField(), 'priya');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ms. Priya Sharma'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Step 2: walk-in + prescription, Next.
    await tester.tap(find.text('Walk-in'));
    await tester.pumpAndSettle();
    const values = {
      'odSph': '-2.25',
      'odCyl': '-0.75',
      'odAxis': '90',
      'osSph': '-1.50',
      'osCyl': '-0.50',
      'osAxis': '85',
    };
    for (final e in values.entries) {
      await tester.enterText(find.byKey(ValueKey('rx-${e.key}')), e.value);
    }
    await tester.enterText(find.byKey(const ValueKey('rx-add')), '1.00');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Step 3 (frame mode default): add one frame line, Next.
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Titan'); // brand
    await tester.enterText(fields.at(1), 'TT-9999'); // model code
    await tester.enterText(fields.at(3), '3000'); // MRP
    await tester.enterText(fields.at(4), '2500'); // offer price
    await tester.tap(find.text('Add to order'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
  }

  testWidgets('billing computes the balance and Save Order confirms',
      (tester) async {
    await pump(tester);
    await walkToBilling(tester);

    // Step 4: items total ₹2,500; blank discount/advance → balance
    // equals the total (both rows show ₹2,500).
    expect(find.textContaining('Step 4 of 5'), findsOneWidget);
    expect(find.text('Items Total'), findsOneWidget);
    expect(find.text('₹2,500'), findsNWidgets(2));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '500'); // discount
    await tester.pumpAndSettle();
    expect(find.text('- ₹500'), findsOneWidget); // discount row
    expect(find.text('₹2,000'), findsOneWidget); // live balance

    await tester.enterText(fields.at(1), '1000'); // advance
    await tester.pumpAndSettle();
    expect(find.text('₹1,000'), findsOneWidget); // live balance

    // Payment method: switch cash → upi.
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('upi').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Step 5: the summary recaps everything.
    expect(find.textContaining('Step 5 of 5'), findsOneWidget);
    expect(find.text('ABC-1'), findsOneWidget);
    expect(find.text('Ms. Priya Sharma'), findsOneWidget);
    expect(find.text('Walk-in'), findsOneWidget);
    expect(find.text('Frame — Titan TT-9999'), findsOneWidget);
    // ₹2,500 twice: the item line's trailing total + the Items Total
    // row (qty 1 × 2500).
    expect(find.text('₹2,500'), findsNWidgets(2));
    expect(find.text('₹500'), findsOneWidget); // discount row
    expect(find.text('₹1,000'), findsNWidgets(2)); // advance + balance

    await tester.tap(find.text('Save Order'));
    await tester.pumpAndSettle();

    // Back on the orders list; the repo holds the confirmed order.
    expect(find.text('5 of 5 orders'), findsOneWidget);
    expect(find.text('ORDER ABC-1'), findsOneWidget);
    final orders = await container.read(orderRepositoryProvider).list();
    final saved = orders.firstWhere((o) => o.orderNumber == 'ABC-1');
    expect(saved.status, OrderStatus.confirmed);
    expect(saved.discount, 500);
    expect(saved.advance, 1000);
    expect(saved.paymentMethod, 'upi');
  });

  testWidgets('advance above the balance shows the engine error',
      (tester) async {
    await pump(tester);
    await walkToBilling(tester);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(1), '99999'); // advance
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // The engine's ValidationException surfaces as a SnackBar and
    // the wizard stays on step 4.
    expect(find.textContaining('Step 4 of 5'), findsOneWidget);
    expect(
      find.textContaining('advance cannot exceed the balance'),
      findsOneWidget,
    );
  });
}
