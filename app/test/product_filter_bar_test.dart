import 'package:app/theme/app_theme.dart';
import 'package:app/utils/product_filters.dart';
import 'package:app/widgets/product_filter_bar.dart';
import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: buildAppTheme(),
    home: Scaffold(body: child),
  );
}

// Fake catalogue with distinct category/gender/material values so the
// cascading subsets are easy to assert.
const _frames = [
  Frame(
    id: 'f1',
    brandName: 'BrandA',
    modelCode: 'M1',
    size: '50',
    frameCategory: 'Full Rim',
    gender: 'Men',
    frameMaterial: 'Acetate',
    frameShape: 'Round',
    frameColor: 'Black',
    warranty: '1 Year',
    mrp: 100,
    offerPrice: 90,
  ),
  Frame(
    id: 'f2',
    brandName: 'BrandB',
    modelCode: 'M2',
    size: '48',
    frameCategory: 'Half Rim',
    gender: 'Women',
    frameMaterial: 'Metal',
    frameShape: 'Oval',
    frameColor: 'Gold',
    warranty: '2 Year',
    mrp: 200,
    offerPrice: 180,
  ),
  Frame(
    id: 'f3',
    brandName: 'BrandC',
    modelCode: 'M3',
    size: '52',
    frameCategory: 'Full Rim',
    gender: 'Women',
    frameMaterial: 'Titanium',
    frameShape: 'Square',
    frameColor: 'Silver',
    warranty: '1 Year',
    mrp: 300,
    offerPrice: 250,
  ),
  Frame(
    id: 'f4',
    brandName: 'BrandD',
    modelCode: 'M4',
    size: '46',
    frameCategory: 'Rimless',
    gender: 'Men',
    frameMaterial: 'Acetate',
    frameShape: 'Round',
    frameColor: 'Black',
    warranty: '2 Year',
    mrp: 150,
    offerPrice: 120,
  ),
];

ProductFilterBar<Frame> _bar({
  ActiveFilters filters = const {},
  void Function(String, String)? onChanged,
  VoidCallback? onClear,
}) {
  return ProductFilterBar<Frame>(
    products: _frames,
    fields: frameFilterFields,
    filters: filters,
    onChanged: onChanged ?? (k, v) {},
    onClear: onClear ?? () {},
  );
}

void main() {
  testWidgets('all six dropdowns render with labels and an All option', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(_bar()));

    for (final label in [
      'Category',
      'Gender',
      'Material',
      'Shape',
      'Color',
      'Warranty',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.byType(DropdownButtonFormField<String>), findsNWidgets(6));
    // Every dropdown sits at '' so each displays its 'All' item.
    expect(find.text('All'), findsNWidgets(6));
    // No filter active -> no clear button.
    expect(find.text('Clear all filters'), findsNothing);

    // Opening a dropdown shows the 'All' item plus the option list.
    await tester.tap(find.byKey(const ValueKey('frameCategory-')));
    await tester.pumpAndSettle();
    expect(find.text('All'), findsNWidgets(7));
    expect(find.text('Full Rim'), findsOneWidget);
    expect(find.text('Half Rim'), findsOneWidget);
    expect(find.text('Rimless'), findsOneWidget);
  });

  testWidgets('selecting a value calls onChanged with key and value', (
    tester,
  ) async {
    final calls = <List<String>>[];
    await tester.pumpWidget(
      _wrap(_bar(onChanged: (k, v) => calls.add([k, v]))),
    );

    await tester.tap(find.byKey(const ValueKey('gender-')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Men'));
    await tester.pumpAndSettle();

    expect(calls, [
      ['gender', 'Men'],
    ]);
  });

  testWidgets('cascading: gender=Men narrows the Category options', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(_bar(filters: {'gender': 'Men'})));

    // The field's own current value renders as its dropdown selection.
    expect(find.text('Men'), findsOneWidget);

    // Men frames are f1 (Full Rim) and f4 (Rimless) only, so the
    // Category dropdown's popup lists exactly those categories.
    await tester.tap(find.byKey(const ValueKey('frameCategory-')));
    await tester.pumpAndSettle();
    expect(find.text('Full Rim'), findsOneWidget);
    expect(find.text('Rimless'), findsOneWidget);
    expect(find.text('Half Rim'), findsNothing);
  });

  testWidgets('Clear all filters appears only when a filter is active', (
    tester,
  ) async {
    var cleared = 0;
    await tester.pumpWidget(_wrap(_bar(onClear: () => cleared++)));
    expect(find.text('Clear all filters'), findsNothing);

    await tester.pumpWidget(
      _wrap(_bar(filters: {'gender': 'Men'}, onClear: () => cleared++)),
    );
    expect(find.text('Clear all filters'), findsOneWidget);

    await tester.tap(find.text('Clear all filters'));
    await tester.pump();
    expect(cleared, 1);
  });
}
