import 'package:app_material/providers/order_wizard_provider.dart';
import 'package:app_material/providers/orders_provider.dart';
import 'package:app_material/widgets/frame_entry_section.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// FrameEntrySection tests — the direct-entry frame form of wizard
/// step 3. Category sits at the top (owner request); the Description
/// field auto-fills with the typed/selected values and is free-form:
/// once edited manually, auto-fill stops and the user's text wins
/// (owner decision). A successful add stores the FrameSnapshot (with
/// the description in `notes`) on the draft order and resets the
/// form; invalid input shows a clean SnackBar and adds nothing. The
/// wizard is pointed at the mock draft order o2 (draft = editable).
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

  TextFormField fieldAt(WidgetTester tester, int index) =>
      tester.widget<TextFormField>(find.byType(TextFormField).at(index));

  testWidgets('category is the first field; description auto-fills',
      (tester) async {
    await pump(tester);

    // Dropdown serial order (owner request): category, gender,
    // material, size, shape, color, warranty.
    final dropdownLabels = [
      for (final d in tester.widgetList<DropdownButtonFormField<String>>(
        find.byType(DropdownButtonFormField<String>),
      ))
        d.decoration.labelText,
    ];
    expect(
      dropdownLabels,
      ['Category', 'Gender', 'Material', 'Size', 'Shape', 'Color', 'Warranty'],
    );

    // Typing brand + model auto-fills the description (field index 4:
    // brand, model, MRP, offer, description).
    await tester.enterText(find.byType(TextFormField).at(0), 'Titan');
    await tester.enterText(find.byType(TextFormField).at(1), 'TT-9999');
    await tester.pumpAndSettle();

    final description = fieldAt(tester, 4).controller!.text;
    // Serial order: category first, then brand, model, size, ...
    expect(description, startsWith('Frame · Titan · TT-9999'));
    expect(description, contains('Small')); // default size dropdown
  });

  testWidgets('untouched description is stored as the auto-filled text',
      (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'Titan');
    await tester.enterText(find.byType(TextFormField).at(1), 'TT-9999');
    await tester.enterText(find.byType(TextFormField).at(2), '3000');
    await tester.enterText(find.byType(TextFormField).at(3), '2500');

    await tester.tap(find.text('Add to order'));
    await tester.pumpAndSettle();

    final frameLines = (await items())
        .where((i) => i.productType == OrderItemType.frame)
        .toList();
    expect(frameLines, hasLength(2)); // mock oi3 + the new line
    final added = frameLines.last;
    expect(added.frame?.brandName, 'Titan');
    expect(added.unitPrice, 2500);
    expect(added.frame?.notes, startsWith('Frame · Titan · TT-9999'));
    expect(added.frame?.notes, contains('Small'));

    // Form reset: text fields cleared, description re-synced to the
    // reset dropdowns (no 'Titan' left).
    expect(fieldAt(tester, 0).controller!.text, isEmpty);
    final afterReset = fieldAt(tester, 4).controller!.text;
    expect(afterReset, isNot(contains('Titan')));
    expect(afterReset, contains('Small'));
  });

  testWidgets('manual description edit wins over later field changes',
      (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'Titan');
    await tester.enterText(find.byType(TextFormField).at(1), 'TT-9999');
    await tester.enterText(find.byType(TextFormField).at(2), '3000');
    await tester.enterText(find.byType(TextFormField).at(3), '2500');

    // Edit the description manually — auto-fill must stop.
    await tester.enterText(
      find.byType(TextFormField).at(4),
      'Custom frame for gift',
    );
    // Change a dropdown afterwards: the manual text must survive.
    await tester.tap(find.byKey(const ValueKey('Size-Small')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Large').last);
    await tester.pumpAndSettle();

    expect(
      fieldAt(tester, 4).controller!.text,
      'Custom frame for gift',
    );

    await tester.tap(find.text('Add to order'));
    await tester.pumpAndSettle();

    final frameLines = (await items())
        .where((i) => i.productType == OrderItemType.frame)
        .toList();
    expect(frameLines.last.frame?.notes, 'Custom frame for gift');
    expect(frameLines.last.frame?.size, 'Large');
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
    await tester.enterText(find.byType(TextFormField).at(2), '3000');
    await tester.enterText(find.byType(TextFormField).at(3), '2500');
    await tester.enterText(find.widgetWithText(TextField, 'Qty'), '0');
    final before = (await items()).length;

    await tester.tap(find.text('Add to order'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid quantity (1 or more)'), findsOneWidget);
    expect((await items()).length, before);
  });
}
