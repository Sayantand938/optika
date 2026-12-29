import 'package:app_material/theme/app_theme.dart';
import 'package:app_material/widgets/app_shell.dart';
import 'package:app_material/widgets/premium_bottom_nav.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_loader.dart';

/// Order preview kebab tests — Edit order, Share PDF, Cancel order,
/// and Delete are always visible for every order. Edit is draft-only
/// (SnackBar on placed/cancelled). Cancel works for draft/placed/
/// ready; delivered + cancelled show a SnackBar. Delete works for
/// every status except cancelled (SnackBar). Deleting confirms,
/// removes, and pops back.
/// Mock data: OPT-101 (placed), OPT-102 (draft), OPT-103 (ready),
/// OPT-104 (cancelled).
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

  Future<void> openPreview(WidgetTester tester, String orderNumber) async {
    await openOrders(tester);
    await tester.tap(find.text('ORDER $orderNumber').first);
    await tester.pumpAndSettle();
  }

  Future<void> openKebab(WidgetTester tester) async {
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
  }

  testWidgets('kebab shows all four items for a draft order',
      (tester) async {
    await pump(tester);
    await openPreview(tester, 'OPT-102');
    await openKebab(tester);
    expect(find.text('Edit order'), findsOneWidget);
    expect(find.text('Share PDF'), findsOneWidget);
    expect(find.text('Cancel order'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
  });

  testWidgets('kebab shows all four items for a placed order',
      (tester) async {
    await pump(tester);
    await openPreview(tester, 'OPT-101');
    await openKebab(tester);
    expect(find.text('Edit order'), findsOneWidget);
    expect(find.text('Share PDF'), findsOneWidget);
    expect(find.text('Cancel order'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
  });

  testWidgets('edit on a placed order shows a SnackBar',
      (tester) async {
    await pump(tester);
    await openPreview(tester, 'OPT-101');
    await openKebab(tester);
    await tester.tap(find.text('Edit order'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Only draft orders can be edited'),
      findsOneWidget,
    );
    // Still on the preview page — no navigation happened.
    expect(find.byTooltip('More actions'), findsOneWidget);
  });

  testWidgets('delete on a cancelled order shows a SnackBar',
      (tester) async {
    await pump(tester);
    await openPreview(tester, 'OPT-104');
    await openKebab(tester);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Cancelled orders cannot be deleted'),
      findsOneWidget,
    );
    expect(find.byTooltip('More actions'), findsOneWidget);
  });

  testWidgets('delete on a placed order confirms and removes it',
      (tester) async {
    await pump(tester);
    await openPreview(tester, 'OPT-101');
    await openKebab(tester);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    // Confirmation dialog appears.
    expect(find.text('Delete order?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    // Popped back to the orders list; OPT-101 is gone (3 remain).
    expect(find.text('3 of 3 orders'), findsOneWidget);
    expect(find.text('ORDER OPT-101'), findsNothing);
  });

  testWidgets('delete on a draft order confirms and removes it',
      (tester) async {
    await pump(tester);
    await openPreview(tester, 'OPT-102');
    await openKebab(tester);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    // Confirmation dialog appears.
    expect(find.text('Delete order?'), findsOneWidget);
    expect(
      find.text('Order OPT-102 will be permanently deleted.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    // Popped back to the orders list; the draft is gone (3 remain).
    expect(find.text('3 of 3 orders'), findsOneWidget);
    expect(find.text('ORDER OPT-102'), findsNothing);
  });

  testWidgets('delete dialog cancel keeps the order', (tester) async {
    await pump(tester);
    await openPreview(tester, 'OPT-102');
    await openKebab(tester);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Still on the preview page.
    expect(find.byTooltip('More actions'), findsOneWidget);
  });

  testWidgets('edit order opens the wizard prefilled at step 1',
      (tester) async {
    await pump(tester, height: 1600);
    await openPreview(tester, 'OPT-102');
    await openKebab(tester);
    await tester.tap(find.text('Edit order'));
    await tester.pumpAndSettle();

    // Edit-mode chrome: title + close button (no discard).
    expect(find.text('Edit Order'), findsOneWidget);
    expect(find.byTooltip('Close'), findsOneWidget);
    expect(find.byTooltip('Discard draft'), findsNothing);
    expect(find.textContaining('Step 1 of 5'), findsOneWidget);

    // Step 1 prefilled from OPT-102: Prefix 'OPT' + Suffix '102'
    // side by side, priority urgent.
    expect(
      tester
          .widget<TextFormField>(find.widgetWithText(TextFormField, 'Prefix'))
          .controller!
          .text,
      'OPT',
    );
    expect(
      tester
          .widget<TextFormField>(find.widgetWithText(TextFormField, 'Suffix'))
          .controller!
          .text,
      '102',
    );
    expect(find.text('Urgent'), findsOneWidget);
  });

  testWidgets('edit step 1 submit updates the existing order header',
      (tester) async {
    await pump(tester, height: 1600);
    await openPreview(tester, 'OPT-102');
    await openKebab(tester);
    await tester.tap(find.text('Edit order'));
    await tester.pumpAndSettle();

    // Change the notes field, then submit step 1.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Notes (optional)'),
      'Edited notes',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Advanced to step 2; the banner shows edit mode.
    expect(find.textContaining('Step 2 of 5'), findsOneWidget);
    expect(find.text('Editing order OPT-102'), findsOneWidget);
  });

  testWidgets('edit mode close button pops without deleting the order',
      (tester) async {
    await pump(tester, height: 1600);
    await openPreview(tester, 'OPT-102');
    await openKebab(tester);
    await tester.tap(find.text('Edit order'));
    await tester.pumpAndSettle();

    // Close immediately without changes — back on the preview.
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('More actions'), findsOneWidget);
  });
}
