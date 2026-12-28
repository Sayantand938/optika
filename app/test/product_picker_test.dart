import 'package:app/theme/app_theme.dart';
import 'package:app/widgets/product_picker.dart';
import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: buildAppTheme(),
    home: Scaffold(body: child),
  );
}

Frame _frame({
  required String id,
  required String brand,
  required String model,
  String shape = 'Round',
  String color = 'Black',
  double price = 1999,
}) {
  return Frame(
    id: id,
    brandName: brand,
    modelCode: model,
    size: '52-18-140',
    frameCategory: 'Full Rim',
    gender: 'Unisex',
    frameMaterial: 'Acetate',
    frameShape: shape,
    frameColor: color,
    warranty: '1 Year',
    mrp: price + 500,
    offerPrice: price,
  );
}

Lens _lens({
  required String id,
  required String brand,
  required String model,
  String type = 'Single Vision',
  double index = 1.5,
  double price = 999,
}) {
  return Lens(
    id: id,
    brandName: brand,
    modelCode: model,
    lensType: type,
    lensMaterial: 'CR-39',
    lensCoating: 'Anti Reflection',
    lensIndex: index,
    mrp: price + 200,
    offerPrice: price,
  );
}

final _frames = [
  _frame(id: 'f1', brand: 'Ray-Ban', model: 'RB1'),
  _frame(
    id: 'f2',
    brand: 'Fastrack',
    model: 'F1',
    shape: 'Square',
    color: 'Tortoise',
    price: 1499,
  ),
];
final _lenses = [
  _lens(id: 'l1', brand: 'Zeiss', model: 'Z1'),
  _lens(
    id: 'l2',
    brand: 'Hoya',
    model: 'H1',
    type: 'Progressive',
    index: 1.67,
    price: 2499,
  ),
];

Finder get _searchField => find.byWidgetPredicate(
  (w) => w is TextField && w.decoration?.hintText == 'Search brand or model…',
);
Finder get _qtyField => find.byWidgetPredicate(
  (w) => w is TextField && w.keyboardType == TextInputType.number,
);

double _addOpacity(WidgetTester tester) => tester
    .widget<Opacity>(
      find.descendant(
        of: find.byType(ProductPicker),
        matching: find.byType(Opacity),
      ),
    )
    .opacity;

void main() {
  testWidgets('Frame/Lens toggle switches the list and resets body state', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        ProductPicker(frames: _frames, lenses: _lenses, onAdd: (_, _, _, _) {}),
      ),
    );
    expect(find.text('Ray-Ban RB1'), findsOneWidget);
    expect(find.text('Fastrack F1'), findsOneWidget);
    expect(find.text('Zeiss Z1'), findsNothing);

    // Dirty the body state: search text and quantity.
    await tester.enterText(_searchField, 'ray');
    await tester.enterText(_qtyField, '5');
    await tester.pump();
    expect(find.text('Fastrack F1'), findsNothing);

    // Toggle to Lens: lens list shows, frame list gone, state reset.
    await tester.tap(find.text('Lens'));
    await tester.pump();
    expect(find.text('Zeiss Z1'), findsOneWidget);
    expect(find.text('Hoya H1'), findsOneWidget);
    expect(find.text('Ray-Ban RB1'), findsNothing);
    expect(tester.widget<TextField>(_searchField).controller!.text, isEmpty);
    expect(tester.widget<TextField>(_qtyField).controller!.text, '1');

    // Toggle back: the full frame list is back (search was reset).
    await tester.tap(find.text('Frame'));
    await tester.pump();
    expect(find.text('Ray-Ban RB1'), findsOneWidget);
    expect(find.text('Fastrack F1'), findsOneWidget);
  });

  testWidgets('Search narrows the list by brand and model', (tester) async {
    await tester.pumpWidget(
      _wrap(
        ProductPicker(frames: _frames, lenses: _lenses, onAdd: (_, _, _, _) {}),
      ),
    );
    await tester.enterText(_searchField, 'fast');
    await tester.pump();
    expect(find.text('Fastrack F1'), findsOneWidget);
    expect(find.text('Ray-Ban RB1'), findsNothing);

    await tester.enterText(_searchField, 'rb1');
    await tester.pump();
    expect(find.text('Ray-Ban RB1'), findsOneWidget);
    expect(find.text('Fastrack F1'), findsNothing);

    await tester.enterText(_searchField, 'zzz');
    await tester.pump();
    expect(
      find.text(
        'No products match — loosen the filters or add products from the Products page first.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Applying a filter dropdown narrows the list', (tester) async {
    await tester.pumpWidget(
      _wrap(
        ProductPicker(frames: _frames, lenses: _lenses, onAdd: (_, _, _, _) {}),
      ),
    );
    // Open the Shape dropdown (frameShape, currently unset) and pick Round.
    await tester.tap(find.byKey(const ValueKey('frameShape-')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Round'));
    await tester.pumpAndSettle();
    expect(find.text('Ray-Ban RB1'), findsOneWidget);
    expect(find.text('Fastrack F1'), findsNothing); // Square filtered out
  });

  testWidgets('Tapping a row selects it and prefills the filter dropdowns', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        ProductPicker(frames: _frames, lenses: _lenses, onAdd: (_, _, _, _) {}),
      ),
    );
    expect(_addOpacity(tester), 0.5); // Add disabled before selection

    await tester.tap(find.text('Ray-Ban RB1'));
    await tester.pump();

    expect(_addOpacity(tester), 1.0); // Add enabled
    // Every dropdown key now carries the product's value (prefilled).
    expect(find.byKey(const ValueKey('frameShape-Round')), findsOneWidget);
    expect(find.byKey(const ValueKey('frameColor-Black')), findsOneWidget);
    expect(find.byKey(const ValueKey('gender-Unisex')), findsOneWidget);
    // The prefilled filters narrow the list to just the selected product.
    expect(find.text('Ray-Ban RB1'), findsOneWidget);
    expect(find.text('Fastrack F1'), findsNothing);
  });

  testWidgets('Add is guarded until selection, calls onAdd, then resets', (
    tester,
  ) async {
    OrderItemType? type;
    String? id;
    int? qty;
    double? price;
    await tester.pumpWidget(
      _wrap(
        ProductPicker(
          frames: _frames,
          lenses: _lenses,
          onAdd: (t, i, q, p) {
            type = t;
            id = i;
            qty = q;
            price = p;
          },
        ),
      ),
    );

    // Disabled: tapping Add does nothing.
    expect(_addOpacity(tester), 0.5);
    await tester.tap(find.text('Add to order'));
    await tester.pump();
    expect(type, isNull);

    // Select a frame, then Add.
    await tester.tap(find.text('Ray-Ban RB1'));
    await tester.pump();
    await tester.tap(find.text('Add to order'));
    await tester.pump();

    expect(type, OrderItemType.frame);
    expect(id, 'f1');
    expect(qty, 1); // default quantity
    expect(price, 1999.0); // the product's offerPrice

    // Selection, quantity and filters reset; the full list is back.
    expect(_addOpacity(tester), 0.5);
    expect(tester.widget<TextField>(_qtyField).controller!.text, '1');
    expect(find.text('Fastrack F1'), findsOneWidget);
  });

  testWidgets('Quantity input changes the passed quantity', (tester) async {
    int? qty;
    await tester.pumpWidget(
      _wrap(
        ProductPicker(
          frames: _frames,
          lenses: _lenses,
          onAdd: (t, i, q, p) => qty = q,
        ),
      ),
    );
    await tester.enterText(_qtyField, '3');
    await tester.tap(find.text('Ray-Ban RB1'));
    await tester.pump();
    await tester.tap(find.text('Add to order'));
    await tester.pump();
    expect(qty, 3);
  });

  testWidgets('Adding a lens passes OrderItemType.lens', (tester) async {
    OrderItemType? type;
    String? id;
    double? price;
    await tester.pumpWidget(
      _wrap(
        ProductPicker(
          frames: _frames,
          lenses: _lenses,
          onAdd: (t, i, q, p) {
            type = t;
            id = i;
            price = p;
          },
        ),
      ),
    );
    await tester.tap(find.text('Lens'));
    await tester.pump();
    await tester.tap(find.text('Zeiss Z1'));
    await tester.pump();
    await tester.tap(find.text('Add to order'));
    await tester.pump();
    expect(type, OrderItemType.lens);
    expect(id, 'l1');
    expect(price, 999.0);
  });
}
