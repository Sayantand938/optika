import 'package:app_material/providers/shop_details_provider.dart';
import 'package:app_material/theme/app_theme.dart';
import 'package:app_material/widgets/app_shell.dart';
import 'package:app_material/widgets/premium_bottom_nav.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_loader.dart';

/// Shop details tests — the More sheet offers the Shop destination,
/// the form prefills from the singleton, saving persists through the
/// engine contract, and the engine's GST validation surfaces.
void main() {
  setUpAll(loadInterFont);
  late ProviderContainer container;

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          title: 'Optika',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(oledLightScheme()),
          darkTheme: buildAppTheme(oledDarkScheme()),
          home: const AppShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Opens the Shop destination through the More sheet.
  Future<void> openShop(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(PremiumBottomNav),
        matching: find.text('More'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shop'));
    await tester.pumpAndSettle();
  }

  testWidgets('More sheet offers Shop; the form prefills the singleton',
      (tester) async {
    await pump(tester);
    await openShop(tester);

    expect(find.text('Shop Name'), findsOneWidget);
    expect(find.text('GST Number'), findsOneWidget);

    // Mock seed prefilled (post-frame fill settled).
    final fields = find.byType(TextFormField);
    expect(
      tester.widget<TextFormField>(fields.at(0)).controller!.text,
      'Optika Opticals',
    );
    expect(
      tester.widget<TextFormField>(fields.at(1)).controller!.text,
      'Arun Prakash',
    );
    expect(
      tester.widget<TextFormField>(fields.at(6)).controller!.text,
      '29ABCDE1234F1Z5',
    );
  });

  testWidgets('saving persists through the engine contract',
      (tester) async {
    await pump(tester);
    await openShop(tester);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Optika Vision Care');
    await tester.enterText(fields.at(6), '29abcde1234f1z5'); // lowercase
    await tester.tap(find.text('Save Details'));
    await tester.pumpAndSettle();

    expect(find.text('Shop details saved'), findsOneWidget);
    final saved =
        await container.read(shopDetailsRepositoryProvider).get();
    expect(saved, isNotNull);
    expect(saved!.name, 'Optika Vision Care');
    // The engine normalizes the GST number to uppercase.
    expect(saved.gstNumber, '29ABCDE1234F1Z5');
  });

  testWidgets('empty required fields block saving', (tester) async {
    await pump(tester);
    await openShop(tester);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), ''); // shop name
    await tester.tap(find.text('Save Details'));
    await tester.pumpAndSettle();

    expect(find.text('Required'), findsOneWidget);
    expect(find.text('Shop details saved'), findsNothing);
  });

  testWidgets('a malformed GST number surfaces the engine error',
      (tester) async {
    await pump(tester);
    await openShop(tester);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(6), '123');
    await tester.tap(find.text('Save Details'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('GST number must be 15'),
      findsOneWidget,
    );
  });
}
