import 'package:app_material/app.dart';
import 'package:app_material/widgets/premium_bottom_nav.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_loader.dart';

/// Products list tests — the lens catalogue (frames are no longer
/// catalogue entries). Client-side search, counts, empty state, the
/// add-lens form, and the preview kebab. Mock catalogue: 5 lenses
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

  /// Tall viewport so the whole add/edit form is built (ListView
  /// builds lazily — a short viewport leaves the Save button
  /// unbuilt and unfindable).
  Future<void> pumpTall(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1600);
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

  testWidgets('products page shows the lens catalogue with count',
      (tester) async {
    await pump(tester);
    await openProducts(tester);

    expect(find.text('5 of 5 lenses'), findsOneWidget);
    expect(find.text('Essilor ES-2000'), findsOneWidget);
    expect(find.text('Hoya HY-100'), findsOneWidget);
    expect(find.byType(Card), findsNWidgets(5));
  });

  testWidgets('search filters the catalogue', (tester) async {
    await pump(tester);
    await openProducts(tester);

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

    expect(find.text('No lenses found'), findsOneWidget);
    expect(find.text('0 of 5 lenses'), findsOneWidget);
  });

  testWidgets('lens card opens the lens preview', (tester) async {
    await pump(tester);
    await openProducts(tester);

    await tester.tap(find.text('Essilor ES-2000'));
    await tester.pumpAndSettle();

    expect(find.text('Coating'), findsOneWidget);
    expect(find.text('Index'), findsOneWidget);
    expect(find.text('Price'), findsOneWidget);
  });

  testWidgets('FAB adds a lens through the add form', (tester) async {
    await pumpTall(tester);
    await openProducts(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Add Lens'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Hoya'); // brand name
    await tester.enterText(fields.at(1), 'HX-500'); // model code
    await tester.enterText(fields.at(2), 'Photochromatic lenses');
    await tester.enterText(fields.at(3), '3000'); // MRP
    await tester.enterText(fields.at(4), '2400'); // offer price
    await tester.tap(find.text('Save Lens'));
    await tester.pumpAndSettle();

    expect(find.text('6 of 6 lenses'), findsOneWidget);
    expect(find.text('Hoya HX-500'), findsOneWidget);
  });

  testWidgets('lens preview kebab deletes the lens', (tester) async {
    await pumpTall(tester);
    await openProducts(tester);

    await tester.tap(find.text('Essilor ES-2000'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete?'), findsOneWidget);
    await tester.tap(find.text('Delete')); // dialog confirm
    await tester.pumpAndSettle();

    expect(find.text('4 of 4 lenses'), findsOneWidget);
    expect(find.text('Essilor ES-2000'), findsNothing);
    expect(find.text('Lens deleted'), findsOneWidget);
  });
}
