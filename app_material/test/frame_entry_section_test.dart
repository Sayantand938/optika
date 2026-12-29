import 'package:app_material/providers/order_wizard_provider.dart';
import 'package:app_material/providers/orders_provider.dart';
import 'package:app_material/widgets/frame_entry_section.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// FrameEntrySection tests — the direct-entry frame form of wizard
/// step 3: a successful add stores a FrameSnapshot (with notes) on
/// the draft order and resets the form; invalid input shows a clean
/// SnackBar and adds nothing. The wizard is pointed at the mock
/// draft order o2 (draft = editable) via orderWizardProvider state.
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
            body: ListView(children: [FrameEntrySection()]),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<List<OrderItem>> items() =>
      container.read(orderRepositoryProvider).listItems('o2');

  testWidgets('adds a frame snapshot line with notes, then resets',
      (tester) async {
    await pump(tester);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Titan'); // brand name
    await tester.enterText(fields.at(1), 'TT-9999'); // model code
    await tester.enterText(fields.at(2), '3000'); // MRP
    await tester.enterText(fields.at(3), '2500'); // offer price
    await tester.enterText(fields.at(4), 'Gift wrap'); // notes

    await tester.tap(find.text('Add to order'));
    await tester.pumpAndSettle();

    final frameLines = (await items())
        .where((i) => i.productType == OrderItemType.frame)
        .toList();
    expect(frameLines, hasLength(2)); // mock oi3 + the new line
    final added = frameLines.last;
    expect(added.frame?.brandName, 'Titan');
    expect(added.frame?.modelCode, 'TT-9999');
    expect(added.frame?.notes, 'Gift wrap');
    expect(added.frame?.size, 'Small'); // first managed/default option
    expect(added.unitPrice, 2500); // snapshot offer price
    expect(added.quantity, 1);
    expect(added.frame?.summary, startsWith('Titan · TT-9999'));

    // Form reset after a successful add.
    final brand = tester.widget<TextFormField>(find.byType(TextFormField).first);
    expect(brand.controller!.text, isEmpty);
  });

  testWidgets('invalid prices show a snackbar and add nothing',
      (tester) async {
    await pump(tester);
    final before = (await items()).length;

    await tester.tap(find.text('Add to order'));
    await tester.pumpAndSettle();

    expect(find.text('Enter valid MRP and offer price'), findsOneWidget);
    expect((await items()).length, before);
  });

  testWidgets('invalid quantity shows a snackbar and adds nothing',
      (tester) async {
    await pump(tester);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(2), '3000'); // MRP
    await tester.enterText(fields.at(3), '2500'); // offer price
    await tester.enterText(find.widgetWithText(TextField, 'Qty'), '0');
    final before = (await items()).length;

    await tester.tap(find.text('Add to order'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid quantity (1 or more)'), findsOneWidget);
    expect((await items()).length, before);
  });
}
