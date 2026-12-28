import 'package:app/main.dart';
import 'package:app/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Settings → Dropdowns UI tests: the accordion renders all 14
/// managed dropdowns from the (in-memory) repository, expands to the
/// option editor, and the add flow updates the list. Runs through the
/// real app shell like the theme settings tests.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppColors.current = AppThemePresets.navy;
  });

  tearDown(() {
    AppColors.current = AppThemePresets.navy;
  });

  Future<void> openSettings(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More destinations'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
  }

  testWidgets('Settings lists all 14 dropdowns with option counts', (
    tester,
  ) async {
    await openSettings(tester);
    expect(find.text('DROPDOWNS'), findsOneWidget);
    for (final name in [
      'Salutation',
      'Gender',
      'Age Group',
      'Role',
      'Frame Category',
      'Frame Material',
      'Frame Shape',
      'Frame Color',
      'Warranty',
      'Lens Type',
      'Lens Material',
      'Lens Coating',
      'Order Priority',
      'Payment Method',
    ]) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('4 options'), findsWidgets);
  });

  testWidgets('expanding a dropdown shows its options and add row', (
    tester,
  ) async {
    await openSettings(tester);
    await tester.scrollUntilVisible(
      find.text('Gender'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Gender'));
    await tester.pumpAndSettle();
    for (final label in ['Male', 'Female', 'Other']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.byTooltip('Rename Male'), findsOneWidget);
    expect(find.byTooltip('Delete Male'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
  });

  testWidgets('adding an option updates the list', (tester) async {
    await openSettings(tester);
    await tester.scrollUntilVisible(
      find.text('Gender'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Gender'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Add'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.byType(TextField).last,
      'Non-binary',
    );
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Non-binary'), findsOneWidget);
    expect(find.text('Added "Non-binary" to Gender'), findsOneWidget);
    final genderHeader = find.ancestor(
      of: find.text('Gender'),
      matching: find.byType(InkWell),
    );
    expect(
      find.descendant(of: genderHeader, matching: find.text('4 options')),
      findsOneWidget,
    );
  });
}
