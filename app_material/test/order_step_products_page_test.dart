import 'package:app_material/providers/order_wizard_provider.dart';
import 'package:app_material/providers/orders_provider.dart';
import 'package:app_material/screens/order_step_products_page.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Wizard step 3 composition tests — Complete mode stacks the frame
/// form and the lens picker under ONE 'Add Complete Eyewear' button
/// (owner request): no per-section Add buttons there, and the combined
/// button adds the frame line + lens line together. Nothing is added
/// when no lens is chosen; an invalid frame form blocks the lens line
/// too (Complete = both halves, never one alone). The wizard is
/// pointed at the mock draft order o2 (draft = editable).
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

  Future<void> pickFirstLens(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('product-dd-')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Essilor').first);
    await tester.pumpAndSettle();
  }

  testWidgets('complete mode shows one combined Add button',
      (tester) async {
    await pump(tester);
    expect(find.text('Add Complete Eyewear'), findsOneWidget);
    expect(find.text('Add to order'), findsNothing);
  });

  testWidgets('combined button without a lens adds nothing',
      (tester) async {
    await pump(tester);
    final before = (await items()).length;

    await tester.tap(find.text('Add Complete Eyewear'));
    await tester.pumpAndSettle();

    expect(find.text('Choose a lens product first'), findsOneWidget);
    expect((await items()).length, before);
  });

  testWidgets('combined button adds the frame + lens lines together',
      (tester) async {
    await pump(tester);
    // Frame fields first (text fields 0..4 = brand, model, MRP,
    // offer, description — the lens customize form is not built yet).
    // Brand is required by the engine's FrameSnapshot validation.
    await tester.enterText(find.byType(TextFormField).at(0), 'Titan');
    await tester.enterText(find.byType(TextFormField).at(1), 'TT-9999');
    await tester.enterText(find.byType(TextFormField).at(2), '3000');
    await tester.enterText(find.byType(TextFormField).at(3), '2500');
    await pickFirstLens(tester);

    await tester.tap(find.text('Add Complete Eyewear'));
    await tester.pumpAndSettle();

    final all = await items();
    // o2 starts with one mock frame line (oi3) and no lens lines.
    final frameLines =
        all.where((i) => i.productType == OrderItemType.frame).toList();
    final lensLines =
        all.where((i) => i.productType == OrderItemType.lens).toList();
    expect(frameLines, hasLength(2));
    expect(lensLines, hasLength(1));
    expect(frameLines.last.frame?.brandName, 'Titan');
    expect(frameLines.last.unitPrice, 2500);
    expect(lensLines.first.productId, 'l1'); // blueprint link
    expect(lensLines.first.unitPrice, 3600);
  });

  testWidgets('invalid frame form blocks the lens line too',
      (tester) async {
    await pump(tester);
    await pickFirstLens(tester);
    final before = (await items()).length;

    await tester.tap(find.text('Add Complete Eyewear'));
    await tester.pumpAndSettle();

    expect(find.text('Enter valid MRP and offer price'), findsOneWidget);
    expect((await items()).length, before);
  });
}
