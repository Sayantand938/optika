import 'package:app_material/screens/settings_page.dart';
import 'package:app_material/theme/app_theme.dart';
import 'package:app_material/widgets/app_shell.dart';
import 'package:app_material/widgets/premium_bottom_nav.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_loader.dart';

/// Settings → dropdown management tests. Each test pumps a fresh
/// ProviderContainer, so the in-memory dropdown repository starts
/// from the catalog defaults every time. Settings lives in the More
/// sheet at compact width, mirroring the real user flow.
void main() {
  setUpAll(loadInterFont);

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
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

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(PremiumBottomNav),
        matching: find.text('More'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
  }

  Future<void> expandSalutation(WidgetTester tester) async {
    await tester.tap(find.text('Salutation'));
    await tester.pumpAndSettle();
  }

  testWidgets('settings lists every managed dropdown under group headings',
      (tester) async {
    await pump(tester);
    await openSettings(tester);

    expect(find.text('Dropdowns'), findsOneWidget);
    for (final heading in [
      'Customers',
      'Consultants',
      'Frames',
      'Lenses',
      'Orders',
      'Appointments',
    ]) {
      expect(
        find.descendant(
          of: find.byType(SettingsPage),
          matching: find.text(heading),
        ),
        findsOneWidget,
      );
    }
    expect(find.text('Salutation'), findsOneWidget);
    expect(find.text('Gender'), findsOneWidget);
    expect(find.text('Payment Method'), findsOneWidget);
    expect(find.text('Appointment Time Slot'), findsOneWidget);
    expect(find.text('10 options'), findsOneWidget);
  });

  testWidgets('expanding a dropdown shows its options and add form',
      (tester) async {
    await pump(tester);
    await openSettings(tester);
    await expandSalutation(tester);

    expect(find.text('Mr.'), findsOneWidget);
    expect(find.text('Dr.'), findsOneWidget);
    expect(find.text('New salutation option'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
  });

  testWidgets('adding an option updates the list', (tester) async {
    await pump(tester);
    await openSettings(tester);
    await expandSalutation(tester);

    await tester.enterText(find.byType(TextField), 'Mx.');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Mx.'), findsOneWidget);
    expect(find.text('5 options'), findsOneWidget);
    expect(
      find.text('Added "Mx." to Salutation'),
      findsOneWidget,
    );
  });

  testWidgets('adding a duplicate shows the validation error',
      (tester) async {
    await pump(tester);
    await openSettings(tester);
    await expandSalutation(tester);

    await tester.enterText(find.byType(TextField), 'Mr.');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(
      find.text('Option "Mr." already exists'),
      findsOneWidget,
    );
    expect(find.text('4 options'), findsWidgets);
  });

  testWidgets('renaming an option inline updates the list',
      (tester) async {
    await pump(tester);
    await openSettings(tester);
    await expandSalutation(tester);

    await tester.tap(find.byTooltip('Rename Mr.'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Mr.'),
      'Mister',
    );
    await tester.tap(find.byTooltip('Save rename'));
    await tester.pumpAndSettle();

    expect(find.text('Mister'), findsOneWidget);
    expect(find.text('Mr.'), findsNothing);
  });

  testWidgets('deleting an option removes it', (tester) async {
    await pump(tester);
    await openSettings(tester);
    await expandSalutation(tester);

    await tester.tap(find.byTooltip('Delete Ms.'));
    await tester.pumpAndSettle();

    expect(find.text('Ms.'), findsNothing);
    expect(find.text('Mr.'), findsOneWidget);
    expect(find.text('Mrs.'), findsOneWidget);
  });
}
