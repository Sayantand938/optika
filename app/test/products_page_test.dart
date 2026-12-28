import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app/main.dart';
import 'package:app/navigation/app_nav.dart';
import 'package:app/screens/frame_table.dart';
import 'package:app/screens/lens_table.dart';

void main() {
  testWidgets('Products page lists mock frames; toggle switches to lenses', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Products'));
    await tester.pumpAndSettle();

    expect(find.text('5 of 5 frames'), findsOneWidget);
    expect(find.text('Titan'), findsOneWidget);
    expect(find.text('Ray-Ban'), findsOneWidget);
    expect(find.text('Model Code'), findsOneWidget); // table header

    // Segmented toggle switches the table and the count noun.
    await tester.tap(find.text('Lenses'));
    await tester.pumpAndSettle();
    expect(find.text('5 of 5 lenses'), findsOneWidget);
    expect(find.text('Essilor'), findsWidgets);
    expect(find.text('Titan'), findsNothing);

    await tester.tap(find.text('Frames'));
    await tester.pumpAndSettle();
    expect(find.text('5 of 5 frames'), findsOneWidget);
  });

  testWidgets('Product search filters the active category', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Products'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ray');
    await tester.pumpAndSettle();
    expect(find.text('1 of 5 frames'), findsOneWidget);
    expect(find.text('Ray-Ban'), findsOneWidget);
    expect(find.text('Titan'), findsNothing);

    // Search applies to lenses too, over type/material/coating fields.
    await tester.tap(find.text('Lenses'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'progressive');
    await tester.pumpAndSettle();
    expect(find.text('2 of 5 lenses'), findsOneWidget);
  });

  testWidgets('Frame row opens preview; kebab delete returns to list', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Products'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Titan'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Back to Products'), findsOneWidget);
    // Header is just the back icon + kebab row; brand/model live in the card.
    expect(find.text('Titan TT-1024'), findsNothing);
    expect(find.text('Frame preview'), findsNothing);
    expect(find.text('Titan'), findsOneWidget); // Brand Name row in the card
    // Derived description, never stored.
    expect(
      find.textContaining('Titan · TT-1024 · 52-18-145 · Frame · Male'),
      findsOneWidget,
    );
    expect(find.text('₹2,500'), findsOneWidget);
    expect(find.text('₹1,999'), findsOneWidget);

    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('4 of 4 frames'), findsOneWidget);
    expect(find.text('Titan'), findsNothing);
  });

  testWidgets('Add frame form validates then saves through the engine', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Products'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add frame'));
    await tester.pumpAndSettle();
    expect(find.text('Add Frame'), findsOneWidget);

    // Empty submit — required validators block saving.
    await tester.ensureVisible(find.text('Save Frame'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Frame'));
    await tester.pumpAndSettle();
    expect(find.text('This field is required'), findsWidgets);
    expect(find.text('Add Frame'), findsOneWidget);

    // Field order: Brand Name, Model Code, Size, MRP, Offer Price.
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'TestBrand');
    await tester.enterText(fields.at(1), 'TB-1');
    await tester.enterText(fields.at(2), '50-16-140');
    await tester.enterText(fields.at(3), '1000');
    await tester.enterText(fields.at(4), '1500');

    // Engine rule: offerPrice must not exceed mrp (Rule 6 chain).
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save Frame'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Frame'));
    await tester.pumpAndSettle();
    expect(find.text('offerPrice must not exceed mrp'), findsOneWidget);
    expect(find.text('Add Frame'), findsOneWidget); // still on the form

    await tester.enterText(fields.at(4), '800');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save Frame'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Frame'));
    await tester.pumpAndSettle();

    expect(find.text('6 of 6 frames'), findsOneWidget);
    // The new row is below the fold — ListView.builder builds lazily.
    // Scope the drag to the table: the sidebar menu is also a ListView.
    // warnIfMissed: false — the fixed-width table is wider than the
    // 800px test surface, so the drag origin can sit in clipped space.
    await tester.drag(
      find.descendant(
        of: find.byType(FrameTable),
        matching: find.byType(ListView),
      ),
      const Offset(0, -1000),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(find.text('TestBrand'), findsOneWidget);
  });

  testWidgets('Add lens form saves and appears in the lens table', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Products'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lenses'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add lens'));
    await tester.pumpAndSettle();
    expect(find.text('Add Lens'), findsOneWidget);

    // Field order: Brand Name, Model Code, Lens Index, MRP, Offer Price.
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'TestLens');
    await tester.enterText(fields.at(1), 'TL-9');
    await tester.enterText(fields.at(2), '1.6');
    await tester.enterText(fields.at(3), '3000');
    await tester.enterText(fields.at(4), '2400');

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save Lens'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Lens'));
    await tester.pumpAndSettle();

    expect(find.text('6 of 6 lenses'), findsOneWidget);
    await tester.drag(
      find.descendant(
        of: find.byType(LensTable),
        matching: find.byType(ListView),
      ),
      const Offset(0, -1000),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(find.text('TestLens'), findsOneWidget);
  });

  testWidgets('Editing a frame saves changes back to the list', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Products'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Vogue'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Frame'), findsOneWidget);

    // Field order: Brand Name, Model Code, Size, MRP, Offer Price.
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(1), 'VG-2210-B');

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save Changes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('5 of 5 frames'), findsOneWidget);
    expect(find.text('VG-2210-B'), findsOneWidget);
  });

  testWidgets('Mobile products list renders cards instead of the table', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Products'));
    await tester.pumpAndSettle();

    expect(find.text('5 of 5 frames'), findsOneWidget);
    expect(find.text('Model Code'), findsNothing); // no table header
    expect(find.text('Titan TT-1024'), findsOneWidget); // card title
  });

  testWidgets('Product category persists across navigation', (
    WidgetTester tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(appNavProvider.notifier);

    notifier.navigate(PageId.products);
    notifier.selectProductCategory(ProductCategory.lens);
    expect(
      container.read(appNavProvider).productCategory,
      ProductCategory.lens,
    );

    notifier.navigate(PageId.customers);
    notifier.navigate(PageId.products);
    expect(
      container.read(appNavProvider).productCategory,
      ProductCategory.lens,
    );
  });
}
