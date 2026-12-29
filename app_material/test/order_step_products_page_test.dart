import 'package:app_material/providers/order_wizard_provider.dart';
import 'package:app_material/providers/orders_provider.dart';
import 'package:app_material/screens/order_step_products_page.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Wizard step 3 composition tests — the Complete mode is dropped
/// (owner request): a two-way Frame/Lens selector chooses the section,
/// each with its own Add button, and both line kinds can land on the
/// same order by switching modes. The wizard is pointed at the mock
/// draft order o2 (draft = editable).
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
    tester.view.physicalSize = const Size(400, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(body: OrderStepProductsPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<List<OrderItem>> items() =>
      container.read(orderRepositoryProvider).listItems('o2');

  Finder segment(String label) => find.descendant(
        of: find.byType(SegmentedButton<ProductMode>),
        matching: find.text(label),
      );

  Future<void> pickFirstLens(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('product-dd-')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Essilor').first);
    await tester.pumpAndSettle();
  }

  testWidgets('selector offers Frame and Lens only, frame mode default',
      (tester) async {
    await pump(tester);
    expect(segment('Frame'), findsOneWidget);
    expect(segment('Lens'), findsOneWidget);
    expect(find.text('Complete'), findsNothing);
    expect(find.text('Add Complete Eyewear'), findsNothing);
    // Default mode is Frame — its own Add button shows.
    expect(find.text('Add to order'), findsOneWidget);
  });

  testWidgets('frame add then lens add land both line kinds on one order',
      (tester) async {
    await pump(tester);
    // Frame mode: text fields 0..4 = brand, model, description,
    // MRP, offer. Brand is required by the engine's FrameSnapshot
    // validation.
    await tester.enterText(find.byType(TextFormField).at(0), 'Titan');
    await tester.enterText(find.byType(TextFormField).at(1), 'TT-9999');
    await tester.enterText(find.byType(TextFormField).at(3), '3000');
    await tester.enterText(find.byType(TextFormField).at(4), '2500');
    await tester.tap(find.text('Add to order'));
    await tester.pumpAndSettle();

    // o2 starts with one mock frame line (oi3) and no lens lines.
    var all = await items();
    var frameLines =
        all.where((i) => i.productType == OrderItemType.frame).toList();
    expect(frameLines, hasLength(2));
    expect(frameLines.last.frame?.brandName, 'Titan');
    expect(frameLines.last.unitPrice, 2500);

    // Switch to Lens mode, pick a catalogue lens, add it.
    await tester.tap(segment('Lens'));
    await tester.pumpAndSettle();
    await pickFirstLens(tester);
    await tester.tap(find.text('Add to order'));
    await tester.pumpAndSettle();

    all = await items();
    frameLines =
        all.where((i) => i.productType == OrderItemType.frame).toList();
    final lensLines =
        all.where((i) => i.productType == OrderItemType.lens).toList();
    expect(frameLines, hasLength(2)); // untouched by the lens add
    expect(lensLines, hasLength(1));
    expect(lensLines.first.productId, 'l1'); // blueprint link
    expect(lensLines.first.unitPrice, 3600);
  });
}
