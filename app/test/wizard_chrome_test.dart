import 'package:app/theme/app_theme.dart';
import 'package:app/widgets/wizard_actions.dart';
import 'package:app/widgets/wizard_card.dart';
import 'package:app/widgets/wizard_stepper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: buildAppTheme(),
    home: Scaffold(body: child),
  );
}

const _steps = [
  WizardStep(id: 'customer', label: 'Customer'),
  WizardStep(id: 'items', label: 'Items'),
  WizardStep(id: 'review', label: 'Review'),
  WizardStep(id: 'payment', label: 'Payment'),
  WizardStep(id: 'confirm', label: 'Confirm'),
];

void main() {
  testWidgets('Stepper at currentStep=2 shows exactly one check', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(const WizardStepper(steps: _steps, currentStep: 2)),
    );

    expect(find.byIcon(Icons.check), findsOneWidget);
    // Done step (1) shows the check; the active step (2) shows "2".
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('Stepper at currentStep=1 shows no check', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(const WizardStepper(steps: _steps, currentStep: 1)),
    );

    expect(find.byIcon(Icons.check), findsNothing);
  });

  testWidgets('Unimplemented upcoming step shows a (soon) tag', (
    WidgetTester tester,
  ) async {
    const steps = [
      WizardStep(id: 'customer', label: 'Customer'),
      WizardStep(id: 'items', label: 'Items'),
      WizardStep(id: 'payment', label: 'Payment', implemented: false),
    ];
    await tester.pumpWidget(
      _wrap(const WizardStepper(steps: steps, currentStep: 1)),
    );

    // Step 3 is upcoming (not active, not done) and unimplemented.
    expect(find.text('(soon)'), findsOneWidget);
  });

  testWidgets('Unimplemented active step does not show a (soon) tag', (
    WidgetTester tester,
  ) async {
    const steps = [
      WizardStep(id: 'customer', label: 'Customer'),
      WizardStep(id: 'items', label: 'Items', implemented: false),
    ];
    await tester.pumpWidget(
      _wrap(const WizardStepper(steps: steps, currentStep: 2)),
    );

    expect(find.text('(soon)'), findsNothing);
  });

  testWidgets('WizardCard renders title, description and child', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const WizardCard(
          title: 'Customer',
          description: 'Who is this order for?',
          child: Text('child content'),
        ),
      ),
    );

    expect(find.text('Customer'), findsOneWidget);
    expect(find.text('Who is this order for?'), findsOneWidget);
    expect(find.text('child content'), findsOneWidget);
  });

  testWidgets('WizardCard renders without description', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(const WizardCard(title: 'Items', child: Text('child content'))),
    );

    expect(find.text('Items'), findsOneWidget);
    expect(find.text('child content'), findsOneWidget);
  });

  testWidgets('WizardActions renders the error banner when error is set', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        WizardActions(
          error: 'Customer is required',
          children: const [Text('Next')],
        ),
      ),
    );

    expect(find.text('Customer is required'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('WizardActions renders no error banner when error is null', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const WizardActions(
          error: null,
          hint: 'Saved automatically',
          children: [Text('Next')],
        ),
      ),
    );

    expect(find.text('Customer is required'), findsNothing);
    expect(find.text('Saved automatically'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });
}
