import 'package:app_material/providers/order_wizard_provider.dart';
import 'package:app_material/providers/orders_provider.dart';
import 'package:app_material/widgets/product_picker_section.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// ProductPickerSection tests — the catalogue lens flow of wizard
/// step 3: pick a product from the dropdown, add it WITHOUT editing
/// any customize field (regression: prefill used to emit no draft, so
/// pick→add was a silent no-op), and verify the line carries the
/// blueprint product id plus a full LensSnapshot. Also: re-adding the
/// same pick merges, a customized re-pick does not.
void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    container.read(orderWizardProvider.notifier).state = OrderWizardState(
      orderDate: DateTime(2026, 12, 29),
      draftId: 'o2',
    );
  });

  tearDown(() => container.dispose());

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: ListView(children: [ProductPickerSection()]),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<List<OrderItem>> items() =>
      container.read(orderRepositoryProvider).listItems('o2');

  Future<void> pickFirstProduct(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('product-dd-')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Essilor').first);
    await tester.pumpAndSettle();
  }

  testWidgets('pick then add without editing stores id + snapshot',
      (tester) async {
    await pump(tester);
    await pickFirstProduct(tester);

    // The customize form appeared, prefilled from the catalogue lens.
    expect(find.text('Customize'), findsOneWidget);

    await tester.tap(find.text('Add to order'));
    await tester.pumpAndSettle();

    final lensLines = (await items())
        .where((i) => i.productType == OrderItemType.lens)
        .toList();
    expect(lensLines, hasLength(1));
    final added = lensLines.first;
    expect(added.productId, 'l1'); // blueprint link
    expect(added.lens?.brandName, 'Essilor');
    expect(added.lens?.modelCode, 'ES-2000');
    expect(added.lens?.lensIndex, '1.67');
    expect(added.unitPrice, 3600); // snapshot offer price
    expect(added.quantity, 1);
  });

  testWidgets('identical re-pick merges; customized re-pick does not',
      (tester) async {
    await pump(tester);
    await pickFirstProduct(tester);
    await tester.tap(find.text('Add to order'));
    await tester.pumpAndSettle();

    // Same pick again — the form was reset, so pick + add once more.
    await pickFirstProduct(tester);
    await tester.tap(find.text('Add to order'));
    await tester.pumpAndSettle();

    var lensLines = (await items())
        .where((i) => i.productType == OrderItemType.lens)
        .toList();
    expect(lensLines, hasLength(1));
    expect(lensLines.first.quantity, 2); // merged

    // Now customize the price before adding — a different snapshot
    // must create a NEW line, not merge.
    await pickFirstProduct(tester);
    final priceField = find.widgetWithText(TextFormField, 'Offer Price (₹)');
    await tester.enterText(priceField, '3000');
    await tester.tap(find.text('Add to order'));
    await tester.pumpAndSettle();

    lensLines = (await items())
        .where((i) => i.productType == OrderItemType.lens)
        .toList();
    expect(lensLines, hasLength(2));
    expect(lensLines[1].lens?.offerPrice, 3000);
    expect(lensLines[1].unitPrice, 3000);
  });

  testWidgets('picking keeps the whole narrowed list; re-pick switches',
      (tester) async {
    await pump(tester);
    await pickFirstProduct(tester);

    // Reopen the Product dropdown — every catalogue lens must still be
    // listed (regression: picking used to rewrite the filters to the
    // picked product's values, collapsing the list to that one lens).
    await tester.tap(find.byKey(const ValueKey('product-dd-l1')));
    await tester.pumpAndSettle();
    expect(find.text('Essilor'), findsWidgets); // l1 + l4 (+ selected + form)
    expect(find.text('Hoya'), findsOneWidget);
    expect(find.text('Zeiss'), findsOneWidget);
    expect(find.text('Nikon'), findsOneWidget);

    // Pick a different lens directly — the customize form switches to
    // it without clearing filters first.
    await tester.tap(find.text('Hoya'));
    await tester.pumpAndSettle();
    final brand = tester.widget<TextFormField>(
      find.widgetWithText(TextFormField, 'Brand Name'),
    );
    expect(brand.controller!.text, 'Hoya');
    final model = tester.widget<TextFormField>(
      find.widgetWithText(TextFormField, 'Model Code'),
    );
    expect(model.controller!.text, 'HY-100');
  });
}
