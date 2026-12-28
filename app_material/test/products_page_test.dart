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

  testWidgets('switcher matches the app corner and accent design',
      (tester) async {
    await pump(tester);
    await openProducts(tester);

    final button = tester.widget<SegmentedButton<ProductCategory>>(
      find.byType(SegmentedButton<ProductCategory>),
    );
    final shape = button.style!.shape!.resolve(<WidgetState>{})!
        as RoundedRectangleBorder;
    // 25% of the 40dp button height, like every other button.
    expect(
      shape.borderRadius,
      const BorderRadius.all(Radius.circular(10)),
    );
    expect(button.expandedInsets, EdgeInsets.zero); // full width
  });

  testWidgets('frame card opens the frame preview', (tester) async {
    await pump(tester);
    await openProducts(tester);

    await tester.tap(find.text('Titan TT-1024'));
    await tester.pumpAndSettle();

    expect(find.text('Warranty'), findsOneWidget);
    expect(find.text('Price'), findsOneWidget);
    expect(find.text('Material'), findsOneWidget);
  });

  testWidgets('lens card opens the lens preview', (tester) async {
    await pump(tester);
    await openProducts(tester);
    await tester.tap(find.text('Lenses'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Essilor ES-2000'));
    await tester.pumpAndSettle();

    expect(find.text('Coating'), findsOneWidget);
    expect(find.text('Index'), findsOneWidget);
    expect(find.text('Price'), findsOneWidget);
  });

  testWidgets('FAB adds a frame through the add form', (tester) async {
    await pumpTall(tester);
    await openProducts(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Add Frame'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Oakley');
    await tester.enterText(fields.at(1), 'OO-9001');
    await tester.enterText(fields.at(2), 'Medium');
    await tester.enterText(fields.at(3), '2000'); // MRP
    await tester.enterText(fields.at(4), '1500'); // offer price
    await tester.tap(find.text('Save Frame'));
    await tester.pumpAndSettle();

    expect(find.text('6 of 6 frames'), findsOneWidget);
    expect(find.text('Oakley OO-9001'), findsOneWidget);
  });

  testWidgets('FAB adds a lens through the add form', (tester) async {
    await pumpTall(tester);
    await openProducts(tester);
    await tester.tap(find.text('Lenses'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Add Lens'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Hoya');
    await tester.enterText(fields.at(1), 'HX-500');
    await tester.enterText(fields.at(2), '1.6'); // index
    await tester.enterText(fields.at(3), '3000'); // MRP
    await tester.enterText(fields.at(4), '2400'); // offer price
    await tester.tap(find.text('Save Lens'));
    await tester.pumpAndSettle();

    expect(find.text('6 of 6 lenses'), findsOneWidget);
    expect(find.text('Hoya HX-500'), findsOneWidget);
  });

  testWidgets('frame preview kebab edits the frame', (tester) async {
    await pumpTall(tester);
    await openProducts(tester);

    await tester.tap(find.text('Titan TT-1024'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Frame'), findsOneWidget);
    final fields = find.byType(TextFormField);
    expect(
      tester.widget<TextFormField>(fields.at(0)).controller!.text,
      'Titan',
    ); // prefilled brand
    await tester.enterText(fields.at(2), 'Large'); // size
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Large'), findsOneWidget); // preview Size row
  });

  testWidgets('lens preview kebab deletes the lens', (tester) async {
    await pumpTall(tester);
    await openProducts(tester);
    await tester.tap(find.text('Lenses'));
    await tester.pumpAndSettle();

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
