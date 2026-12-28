import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app/main.dart';
import 'package:app/widgets/avatar.dart';

void main() {
  testWidgets('Consultants desktop table shows the header band and avatars', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Consultants'));
    await tester.pumpAndSettle();

    // 800px test surface is expanded: the navy table renders with its
    // header row and an Avatar in every Name cell.
    expect(find.text('Phone 2'), findsOneWidget); // table header
    expect(find.byType(Avatar), findsWidgets);
    expect(find.text('Dr. Vikram Singh'), findsOneWidget);
    expect(find.text('Ophthalmologist'), findsWidgets); // RoleBadge pills
  });

  testWidgets('Mobile consultants list renders cards instead of the table', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Consultants'));
    await tester.pumpAndSettle();

    // No table header row on phones; consultants appear as cards with
    // the role badge under the name and the fees on the right.
    expect(find.text('Phone 2'), findsNothing);
    expect(find.byType(Avatar), findsWidgets);
    expect(find.text('Dr. Vikram Singh'), findsOneWidget);
    expect(find.text('Ophthalmologist'), findsWidgets);
    expect(find.text('₹1,500'), findsOneWidget);

    // Tapping a card opens the same preview as a desktop row tap.
    await tester.tap(find.text('Dr. Vikram Singh'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Back to Consultants'), findsOneWidget);
    expect(find.text('Dr. Vikram Singh'), findsOneWidget); // card header
    expect(find.byType(Avatar), findsOneWidget); // Avatar lg in the header
  });
}
