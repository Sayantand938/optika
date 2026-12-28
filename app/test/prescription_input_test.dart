import 'package:app/providers/order_consultation_provider.dart';
import 'package:app/theme/app_theme.dart';
import 'package:app/widgets/prescription_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: buildAppTheme(),
    home: Scaffold(body: child),
  );
}

Map<PrescriptionField, String> _values([
  Map<PrescriptionField, String>? overrides,
]) {
  return {...emptyPrescription(), ...?overrides};
}

void main() {
  testWidgets('All seven fields render with their labels', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(PrescriptionInput(values: _values(), onChanged: (_, _) {})),
    );

    expect(find.text('Prescription *'), findsOneWidget);
    expect(find.text('Right eye (OD)'), findsOneWidget);
    expect(find.text('Left eye (OS)'), findsOneWidget);
    // SPH / CYL / AXIS appear once per eye.
    expect(find.text('SPH'), findsNWidgets(2));
    expect(find.text('CYL'), findsNWidgets(2));
    expect(find.text('AXIS'), findsNWidgets(2));
    expect(find.text('PD (mm)'), findsOneWidget);
  });

  testWidgets('Initial values from the map are displayed', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        PrescriptionInput(
          values: _values({
            PrescriptionField.odSph: '-1.75',
            PrescriptionField.odAxis: '45',
            PrescriptionField.pd: '64',
          }),
          onChanged: (_, _) {},
        ),
      ),
    );

    expect(find.text('-1.75'), findsOneWidget);
    expect(find.text('45'), findsOneWidget);
    expect(find.text('64'), findsOneWidget);
  });

  testWidgets('Entering text in odSph calls onChanged with odSph', (
    WidgetTester tester,
  ) async {
    PrescriptionField? changedField;
    String? changedValue;
    await tester.pumpWidget(
      _wrap(
        PrescriptionInput(
          values: _values(),
          onChanged: (field, value) {
            changedField = field;
            changedValue = value;
          },
        ),
      ),
    );

    await tester.enterText(
      find.byKey(ValueKey(PrescriptionField.odSph)),
      '-1.50',
    );

    expect(changedField, PrescriptionField.odSph);
    expect(changedValue, '-1.50');
  });

  testWidgets('Entering text in pd calls onChanged with pd', (
    WidgetTester tester,
  ) async {
    PrescriptionField? changedField;
    String? changedValue;
    await tester.pumpWidget(
      _wrap(
        PrescriptionInput(
          values: _values(),
          onChanged: (field, value) {
            changedField = field;
            changedValue = value;
          },
        ),
      ),
    );

    await tester.enterText(find.byKey(ValueKey(PrescriptionField.pd)), '64');

    expect(changedField, PrescriptionField.pd);
    expect(changedValue, '64');
  });
}
