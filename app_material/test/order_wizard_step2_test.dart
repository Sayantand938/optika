import 'package:app_material/theme/app_theme.dart';
import 'package:app_material/widgets/app_shell.dart';
import 'package:app_material/widgets/premium_bottom_nav.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'font_loader.dart';

const walkInLabel = 'Walk-in';

/// Wizard step 2 (consultation & prescription) tests — rendering,
/// inline validation, walk-in vs consultant paths, engine range
/// errors via SnackBar, and back-navigation. Mock data: 4 orders
/// (OPT-101..104), 5 customers, 4 consultants (Dr. Vikram Singh —
/// Ophthalmologist, Dr. Meera Nair — Optometrist, ...).
void main() {
  setUpAll(loadInterFont);

  /// Tall viewport so the whole step-2 form is built (ListView builds
  /// lazily — a short viewport leaves lower fields unbuilt).
  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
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

  Future<void> openWizard(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(PremiumBottomNav),
        matching: find.text('Orders'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('New order'));
    await tester.pumpAndSettle();
  }

  Finder customerField() => find.widgetWithText(TextField, 'Customer');

  /// Step 1 → step 2: pick Priya, Next (Order ID auto-loads ABC-1).
  Future<void> completeStepOne(WidgetTester tester) async {
    await tester.tap(customerField());
    await tester.pumpAndSettle();
    await tester.enterText(customerField(), 'priya');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ms. Priya Sharma'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
  }

  /// Fills all seven prescription fields with sane values.
  Future<void> fillPrescription(WidgetTester tester, {String add = '1.00'}) async {
    const values = {
      'odSph': '-2.25',
      'odCyl': '-0.75',
      'odAxis': '90',
      'osSph': '-1.50',
      'osCyl': '-0.50',
      'osAxis': '85',
    };
    for (final e in values.entries) {
      await tester.enterText(find.byKey(ValueKey('rx-${e.key}')), e.value);
    }
    await tester.enterText(find.byKey(const ValueKey('rx-add')), add);
    await tester.pumpAndSettle();
  }

  testWidgets('step 2 shows consultation and prescription fields',
      (tester) async {
    await pump(tester);
    await openWizard(tester);
    await completeStepOne(tester);

    expect(find.textContaining('Step 2 of 5'), findsOneWidget);
    expect(find.textContaining('Draft order ABC-1'), findsOneWidget);
    expect(find.text('Consultant'), findsOneWidget);
    expect(find.text('Consultation Date'), findsOneWidget);
    expect(find.text('Prescription *'), findsOneWidget);
    expect(find.text('Right eye (OD)'), findsOneWidget);
    expect(find.text('Left eye (OS)'), findsOneWidget);
    expect(find.text('Walk-in'), findsOneWidget);
    expect(find.text('Same power both eyes'), findsOneWidget);
  });

  testWidgets('same-power switch links both eyes into one editor',
      (tester) async {
    await pump(tester);
    await openWizard(tester);
    await completeStepOne(tester);

    // Fill the right eye, then link both eyes. Values avoid the field
    // hint texts ('-2.25', '-0.75', '90', '1.00') which stay in the
    // widget tree and would pollute find.text counts.
    await tester.enterText(find.byKey(const ValueKey('rx-odSph')), '-2.50');
    await tester.enterText(find.byKey(const ValueKey('rx-odCyl')), '-1.25');
    await tester.enterText(find.byKey(const ValueKey('rx-odAxis')), '95');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Same power both eyes'));
    await tester.pumpAndSettle();

    // Linked: a single shared editor for both eyes.
    expect(find.text('Right eye (OD)'), findsNothing);
    expect(find.text('Left eye (OS)'), findsNothing);
    expect(find.textContaining('Both eyes'), findsOneWidget);

    // Editing the shared editor mirrors into the left eye; unlinking
    // shows both eyes carrying the same values.
    await tester.enterText(find.byKey(const ValueKey('rx-odSph')), '-1.50');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Same power both eyes'));
    await tester.pumpAndSettle();
    expect(find.text('Right eye (OD)'), findsOneWidget);
    expect(find.text('Left eye (OS)'), findsOneWidget);
    expect(find.text('-1.50'), findsNWidgets(2)); // OD + OS SPH
    expect(find.text('-1.25'), findsNWidgets(2)); // OD + OS CYL
    expect(find.text('95'), findsNWidgets(2)); // OD + OS AXIS
  });

  testWidgets('step 2 validates consultant and prescription inline',
      (tester) async {
    await pump(tester);
    await openWizard(tester);
    await completeStepOne(tester);

    // Nothing filled: consultant + 7 prescription fields required
    // (the consultation date defaults to today, so it passes).
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsNWidgets(8));
    expect(find.textContaining('Step 2 of 5'), findsOneWidget);

    // Walk-in hides consultant + date; prescription still required.
    await tester.tap(find.text(walkInLabel));
    await tester.pumpAndSettle();
    expect(find.text('Consultant'), findsNothing);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsNWidgets(7));
    expect(find.textContaining('Step 2 of 5'), findsOneWidget);
  });

  testWidgets('walk-in step 2 with prescription advances to step 3',
      (tester) async {
    await pump(tester);
    await openWizard(tester);
    await completeStepOne(tester);

    await tester.tap(find.text(walkInLabel));
    await tester.pumpAndSettle();
    await fillPrescription(tester);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Step 3 of 5'), findsOneWidget);
    expect(find.text('Order lines (0)'), findsOneWidget);

    // The products page's Back returns to step 2 with values intact.
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Step 2 of 5'), findsOneWidget);
  });

  testWidgets('consultant step 2 saves and advances to step 3',
      (tester) async {
    await pump(tester);
    await openWizard(tester);
    await completeStepOne(tester);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dr. Vikram Singh — Ophthalmologist').last);
    await tester.pumpAndSettle();

    await fillPrescription(tester);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Step 3 of 5'), findsOneWidget);
  });

  testWidgets('engine range errors surface as a SnackBar', (tester) async {
    await pump(tester);
    await openWizard(tester);
    await completeStepOne(tester);

    await tester.tap(find.text(walkInLabel));
    await tester.pumpAndSettle();
    // Add outside the engine's 0..6 diopter sanity range.
    await fillPrescription(tester, add: '8');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Engine _range interpolates doubles: '0.0 and 6.0'.
    expect(find.text('add must be between 0.0 and 6.0'), findsOneWidget);
    expect(find.textContaining('Step 2 of 5'), findsOneWidget);
  });

  testWidgets('near SPH auto-calculates as distance SPH + add',
      (tester) async {
    await pump(tester);
    await openWizard(tester);
    await completeStepOne(tester);

    // Both near displays show '—' before any input.
    expect(find.text('—'), findsNWidgets(2));

    await tester.enterText(find.byKey(const ValueKey('rx-odSph')), '-2.25');
    await tester.enterText(find.byKey(const ValueKey('rx-osSph')), '-3.00');
    await tester.enterText(find.byKey(const ValueKey('rx-add')), '1.00');
    await tester.pumpAndSettle();

    // OD near: -2.25 + 1.00 = -1.25; OS near: -3.00 + 1.00 = -2.00.
    expect(find.text('-1.25'), findsOneWidget);
    expect(find.text('-2.00'), findsOneWidget);

    // Changing the add updates both near values live.
    await tester.enterText(find.byKey(const ValueKey('rx-add')), '2.00');
    await tester.pumpAndSettle();
    expect(find.text('-0.25'), findsOneWidget); // OD: -2.25 + 2.00
    expect(find.text('-1.00'), findsOneWidget); // OS: -3.00 + 2.00
  });
}
