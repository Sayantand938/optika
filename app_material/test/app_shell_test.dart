import 'package:app_material/app.dart';
import 'package:app_material/widgets/premium_bottom_nav.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_loader.dart';

void main() {
  setUpAll(loadInterFont);
  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(400, 800),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
  }

  String appBarTitle(WidgetTester tester) {
    final appBar = tester.widget<AppBar>(find.byType(AppBar));
    return (appBar.title! as Text).data!;
  }

  testWidgets('compact width shows the premium floating bottom nav',
      (tester) async {
    await pump(tester);
    expect(find.byType(PremiumBottomNav), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
    expect(appBarTitle(tester), 'Dashboard');
  });

  testWidgets('tapping a primary destination switches the page',
      (tester) async {
    await pump(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(PremiumBottomNav),
        matching: find.text('Orders'),
      ),
    );
    await tester.pumpAndSettle();
    expect(appBarTitle(tester), 'Orders');
  });

  testWidgets('More opens the sheet with the secondary destinations',
      (tester) async {
    await pump(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(PremiumBottomNav),
        matching: find.text('More'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Products'), findsOneWidget);
    expect(find.text('Consultants'), findsOneWidget);
    expect(find.text('Appointments'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Products'));
    await tester.pumpAndSettle();
    expect(appBarTitle(tester), 'Products');
  });

  testWidgets('medium width shows the NavigationRail with all destinations',
      (tester) async {
    await pump(tester, size: const Size(800, 600));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(PremiumBottomNav), findsNothing);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(appBarTitle(tester), 'Settings');
  });

  testWidgets('expanded width extends the rail', (tester) async {
    await pump(tester, size: const Size(1200, 800));
    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.extended, isTrue);
  });
}
