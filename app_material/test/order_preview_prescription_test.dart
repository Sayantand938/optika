import 'package:app_material/screens/order_preview_page.dart';
import 'package:app_material/widgets/prescription_card.dart';
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Prescription display tests (owner-reported gap: the order preview
/// never showed the prescription, so saved drafts looked like only
/// step 1 was saved — the data was always stored and already rendered
/// in the PDF). Mock order o1 carries a prescription; o2 has none.
void main() {
  const rx = Prescription(
    odSph: -2.25,
    odCyl: -0.75,
    odAxis: 90,
    osSph: -2.50,
    osCyl: -0.50,
    osAxis: 85,
    add: 1.00,
  );

  testWidgets('PrescriptionCard renders both eyes, add and derived near',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: PrescriptionCard(rx: rx)),
      ),
    );
    expect(find.text('Prescription'), findsOneWidget);
    expect(find.text('Right eye (OD)'), findsOneWidget);
    expect(find.text('Left eye (OS)'), findsOneWidget);
    expect(
      find.textContaining('SPH -2.25   CYL -0.75   AXIS 90   Near -1.25'),
      findsOneWidget,
    );
    expect(
      find.textContaining('SPH -2.50   CYL -0.50   AXIS 85   Near -1.50'),
      findsOneWidget,
    );
    expect(find.text('Add 1.00'), findsOneWidget);
  });

  testWidgets('order preview shows the prescription card when present',
      (tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: OrderPreviewPage(orderId: 'o1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Prescription'), findsOneWidget);
    expect(find.textContaining('SPH -2.25'), findsOneWidget);
    expect(find.textContaining('SPH -2.50'), findsOneWidget);
    expect(find.text('Add 1.00'), findsOneWidget);
  });

  testWidgets('order preview shows no prescription card when absent',
      (tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: OrderPreviewPage(orderId: 'o2'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Prescription'), findsNothing);
    expect(find.byType(PrescriptionCard), findsNothing);
  });
}
