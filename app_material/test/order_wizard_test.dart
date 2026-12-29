import 'package:app_material/theme/app_theme.dart';
import 'package:app_material/widgets/app_shell.dart';
import 'package:app_material/widgets/premium_bottom_nav.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_loader.dart';

/// New-order wizard tests — the orders FAB opens the wizard at step 1,
/// the customer combobox filters and offers an inline add-customer row
/// (which saves and comes back prefilled), step 1 validates and saves
/// a draft through the engine contract, and steps 2-5 render
/// placeholders until their own legs land. Mock data: 4 orders
/// (OPT-101..104), 5 customers (Rajesh Kumar, Priya Sharma, ...).
void main() {
  setUpAll(loadInterFont);

  Future<void> pump(WidgetTester tester, {double height = 1000}) async {
    tester.view.physicalSize = Size(400, height);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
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

  Future<void> openOrders(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(PremiumBottomNav),
        matching: find.text('Orders'),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openWizard(WidgetTester tester) async {
    await openOrders(tester);
    await tester.tap(find.byTooltip('New order'));
    await tester.pumpAndSettle();
  }

  /// The combobox search field (label 'Customer').
  Finder customerField() => find.widgetWithText(TextField, 'Customer');

  /// Picks a customer through the combobox by searching their name.
  Future<void> pickCustomer(WidgetTester tester, String query, String name) async {
    await tester.tap(customerField());
    await tester.pumpAndSettle();
    await tester.enterText(customerField(), query);
    await tester.pumpAndSettle();
    await tester.tap(find.text(name));
    await tester.pumpAndSettle();
  }

  testWidgets('orders FAB opens the wizard at step 1', (tester) async {
    await pump(tester);
    await openWizard(tester);

    expect(find.textContaining('New Order'), findsOneWidget);
    expect(find.textContaining('Step 1 of 5'), findsOneWidget);
    expect(find.text('Customer'), findsOneWidget);
    expect(find.text('Order Date'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    // The Order ID row opens preloaded with the next auto number
    // (mock orders are OPT-*, so the first ABC order is ABC-1):
    // Prefix 'ABC' + Suffix '1' side by side.
    expect(
      tester
          .widget<TextFormField>(find.widgetWithText(TextFormField, 'Prefix'))
          .controller!
          .text,
      'ABC',
    );
    expect(
      tester
          .widget<TextFormField>(find.widgetWithText(TextFormField, 'Suffix'))
          .controller!
          .text,
      '1',
    );
  });

  testWidgets('Next without a customer shows a validation error',
      (tester) async {
    await pump(tester);
    await openWizard(tester);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // The combobox is not a FormField, so the wizard notifier's
    // validation surfaces as a SnackBar, like the add forms' errors.
    expect(find.text('Please choose a customer'), findsOneWidget);
    // Still on step 1 — nothing was saved.
    expect(find.textContaining('Step 1 of 5'), findsOneWidget);
  });

  testWidgets('combobox filters and offers inline add on no match',
      (tester) async {
    await pump(tester);
    await openWizard(tester);

    // Focusing with an empty query shows nothing — results only
    // appear once the user types a search.
    await tester.tap(customerField());
    await tester.pumpAndSettle();
    expect(find.text('Ms. Priya Sharma'), findsNothing);

    await tester.enterText(customerField(), 'priya');
    await tester.pumpAndSettle();
    expect(find.text('Ms. Priya Sharma'), findsOneWidget);
    expect(find.text('Mr. Rajesh Kumar'), findsNothing);

    await tester.enterText(customerField(), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Add customer "zzz"'), findsOneWidget);
  });

  testWidgets('step 1 submit saves a draft and advances to step 2',
      (tester) async {
    await pump(tester);
    await openWizard(tester);

    await pickCustomer(tester, 'priya', 'Ms. Priya Sharma');

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Draft saved (ABC prefix auto-assigns seq 1) and the wizard moved
    // to step 2 — the consultation & prescription form.
    expect(find.textContaining('Step 2 of 5'), findsOneWidget);
    expect(find.textContaining('Draft order ABC-1'), findsOneWidget);
    expect(find.text('Prescription *'), findsOneWidget);

    // Back to the orders list: the new draft order is there.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('5 of 5 orders'), findsOneWidget);
    expect(find.text('ORDER ABC-1'), findsOneWidget);
  });

  testWidgets('a manually typed Order ID is used as-is', (tester) async {
    await pump(tester);
    await openWizard(tester);

    await pickCustomer(tester, 'priya', 'Ms. Priya Sharma');

    // Two sections side by side: Prefix and Suffix.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Prefix'),
      'XYZ',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Suffix'),
      '7',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Step 2 of 5'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('5 of 5 orders'), findsOneWidget);
    expect(find.text('ORDER XYZ-7'), findsOneWidget);
  });

  testWidgets('inline add customer saves and comes back prefilled',
      (tester) async {
    // Tall viewport so the whole customer form is built (ListView
    // builds lazily — a short viewport leaves Save unbuilt).
    await pump(tester, height: 1600);
    await openWizard(tester);

    await tester.tap(customerField());
    await tester.pumpAndSettle();
    await tester.enterText(customerField(), 'zzz');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add customer "zzz"'));
    await tester.pumpAndSettle();

    // The customer add page, with the search text prefilled as the
    // first name.
    expect(find.text('Add Customer'), findsOneWidget);
    final firstName = find.widgetWithText(TextFormField, 'First Name');
    expect(
      tester.widget<TextFormField>(firstName).controller!.text,
      'zzz',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Last Name'),
      'Test',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone 1'),
      '9999999999',
    );
    await tester.tap(find.text('Save Customer'));
    await tester.pumpAndSettle();

    // Back on the wizard, the combobox prefilled with the new customer.
    expect(find.textContaining('Step 1 of 5'), findsOneWidget);
    expect(find.text('Mr. zzz Test'), findsOneWidget);

    // The prefilled customer submits cleanly.
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Step 2 of 5'), findsOneWidget);
  });

  testWidgets('discard button deletes the draft and returns to the list',
      (tester) async {
    await pump(tester);
    await openWizard(tester);
    await pickCustomer(tester, 'priya', 'Ms. Priya Sharma');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Draft ABC-1 exists; discard it from the top-right button.
    await tester.tap(find.byTooltip('Discard draft'));
    await tester.pumpAndSettle();
    expect(find.text('Discard draft?'), findsOneWidget);
    expect(find.text('Draft order ABC-1 will be permanently deleted.'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();

    // Back on the orders list; the draft is gone.
    expect(find.text('4 of 4 orders'), findsOneWidget);
    expect(find.text('ORDER ABC-1'), findsNothing);
  });

  testWidgets('discard dialog cancel keeps the wizard open', (tester) async {
    await pump(tester);
    await openWizard(tester);
    await pickCustomer(tester, 'priya', 'Ms. Priya Sharma');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Discard draft'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Step 2 of 5'), findsOneWidget);
  });

  testWidgets('discard with no draft saved just leaves the wizard',
      (tester) async {
    await pump(tester);
    await openWizard(tester);

    await tester.tap(find.byTooltip('Discard draft'));
    await tester.pumpAndSettle();
    expect(find.text('No draft has been saved yet.'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();

    expect(find.text('4 of 4 orders'), findsOneWidget);
  });
}
