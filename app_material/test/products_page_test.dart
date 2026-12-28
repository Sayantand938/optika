import 'package:app_material/app.dart';
import 'package:app_material/screens/products_page.dart';
import 'package:app_material/widgets/premium_bottom_nav.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_loader.dart';

/// Products list tests — frames/lenses SegmentedButton toggle,
/// client-side search, counts and empty state. Mock catalogue:
/// 5 frames (Titan TT-1024, Ray-Ban RB-3447, ...), 5 lenses
/// (Essilor ES-2000, Hoya HY-100, Zeiss ZS-350, ...).
void main() {
  setUpAll(loadInterFont);
  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
  }

  Future<void> openProducts(WidgetTester tester) async {
    // Products is a secondary destination — via the More sheet at
    // compact width.
    await tester.tap(
      find.descendant(
        of: find.byType(PremiumBottomNav),
        matching: find.text('More'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Products').last);
    await tester.pumpAndSettle();
  }

  testWidgets('products page shows the frames catalogue with count',
      (tester) async {
    await pump(tester);
    await openProducts(tester);

    expect(find.byType(SegmentedButton<ProductCategory>), findsOneWidget);
    expect(find.text('5 of 5 frames'), findsOneWidget);
    expect(find.text('Titan TT-1024'), findsOneWidget);
    expect(find.text('Ray-Ban RB-3447'), findsOneWidget);
    expect(find.byType(Card), findsNWidgets(5));
  });

  testWidgets('lenses segment switches the catalogue', (tester) async {
    await pump(tester);
    await openProducts(tester);

    await tester.tap(find.text('Lenses'));
    await tester.pumpAndSettle();

    expect(find.text('5 of 5 lenses'), findsOneWidget);
    expect(find.text('Essilor ES-2000'), findsOneWidget);
    expect(find.text('Titan TT-1024'), findsNothing);
  });

  testWidgets('search filters the active catalogue', (tester) async {
    await pump(tester);
    await openProducts(tester);
    await tester.tap(find.text('Lenses'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'zeiss');
    await tester.pumpAndSettle();

    expect(find.text('1 of 5 lenses'), findsOneWidget);
    expect(find.text('Zeiss ZS-350'), findsOneWidget);
    expect(find.text('Essilor ES-2000'), findsNothing);
  });

  testWidgets('search with no match shows the empty message',
      (tester) async {
    await pump(tester);
    await openProducts(tester);

    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();

    expect(find.text('No frames found'), findsOneWidget);
    expect(find.text('0 of 5 frames'), findsOneWidget);
  });
}
