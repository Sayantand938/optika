import 'package:app_material/theme/app_theme.dart';
import 'package:app_material/widgets/app_shell.dart';
import 'package:app_material/widgets/premium_bottom_nav.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_loader.dart';

/// Order tracking tests — the manual status moves on the preview
/// page (OrderStatusCard) and the Cancel order kebab action.
/// Mock data: OPT-101 (placed), OPT-102 (draft), OPT-103 (ready),
/// OPT-104 (cancelled).
void main() {
  setUpAll(loadInterFont);

  Future<void> pump(WidgetTester tester, {double height = 1600}) async {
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

  Future<void> openPreview(WidgetTester tester, String orderNumber) async {
    await tester.tap(
      find.descendant(
        of: find.byType(PremiumBottomNav),
        matching: find.text('Orders'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ORDER $orderNumber').first);
    await tester.pumpAndSettle();
  }

  Future<void> openKebab(WidgetTester tester) async {
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
  }

  testWidgets('placed order shows Mark Ready and moves to ready',
      (tester) async {
    await pump(tester);
    await openPreview(tester, 'OPT-101');

    expect(find.text('Order tracking'), findsOneWidget);
    expect(find.text('Mark Ready'), findsOneWidget);
    expect(find.text('Mark Delivered'), findsNothing);

    await tester.tap(find.text('Mark Ready'));
    await tester.pumpAndSettle();

    expect(find.text('Mark Delivered'), findsOneWidget);
    expect(find.text('Back to Placed'), findsOneWidget);
    expect(find.text('Mark Ready'), findsNothing);
  });

  testWidgets('ready order moves to delivered and back', (tester) async {
    await pump(tester);
    await openPreview(tester, 'OPT-103');

    expect(find.text('Mark Delivered'), findsOneWidget);
    expect(find.text('Back to Placed'), findsOneWidget);

    await tester.tap(find.text('Mark Delivered'));
    await tester.pumpAndSettle();

    expect(find.text('Back to Ready'), findsOneWidget);
    expect(find.text('Mark Delivered'), findsNothing);

    await tester.tap(find.text('Back to Ready'));
    await tester.pumpAndSettle();

    expect(find.text('Mark Delivered'), findsOneWidget);
  });

  testWidgets('draft and cancelled orders show no tracking card',
      (tester) async {
    await pump(tester);
    await openPreview(tester, 'OPT-102');
    expect(find.text('Order tracking'), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await openPreview(tester, 'OPT-104');
    expect(find.text('Order tracking'), findsNothing);
  });

  testWidgets('cancel order marks a placed order cancelled',
      (tester) async {
    await pump(tester);
    await openPreview(tester, 'OPT-101');
    await openKebab(tester);
    await tester.tap(find.text('Cancel order'));
    await tester.pumpAndSettle();

    expect(find.text('Cancel order?'), findsOneWidget);
    await tester.tap(find.text('Cancel order').last);
    await tester.pumpAndSettle();

    expect(
      find.text('Order OPT-101 cancelled'),
      findsOneWidget,
    );
    // The tracking card is gone (cancelled is terminal).
    expect(find.text('Order tracking'), findsNothing);
  });

  testWidgets('cancel on a cancelled order shows the engine rule',
      (tester) async {
    await pump(tester);
    await openPreview(tester, 'OPT-104');
    await openKebab(tester);
    await tester.tap(find.text('Cancel order'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Only draft, placed or ready orders'),
      findsOneWidget,
    );
    expect(find.text('Cancel order?'), findsNothing);
  });
}
