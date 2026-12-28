import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app/main.dart';
import 'package:app/navigation/app_nav.dart';
import 'package:app/screens/customer_table.dart';
import 'package:app/widgets/avatar.dart';

void main() {
  testWidgets('App shell renders sidebar and dashboard placeholder', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    // Sidebar brand, version footer, and all menu entries.
    expect(find.text('Optika'), findsOneWidget);
    expect(find.text('v1.0.0'), findsOneWidget);
    for (final item in menuItems) {
      // 'Dashboard' also appears as the ComingSoon title.
      expect(find.text(item.label), findsWidgets);
    }
    // Default page is the dashboard ComingSoon placeholder.
    expect(find.text('Coming Soon'), findsOneWidget);
  });

  testWidgets('Customers page lists mock customers and filters by search', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Customers'));
    await tester.pumpAndSettle();

    expect(find.text('Customers'), findsWidgets);
    expect(find.text('6 of 6 customers'), findsOneWidget);
    // Desktop (800px test surface): the navy table with its header band
    // and an Avatar in every Name cell.
    expect(find.text('Age Group'), findsOneWidget);
    expect(find.byType(Avatar), findsWidgets);
    expect(find.text('Mr. Rajesh Kumar'), findsOneWidget);
    expect(find.text('Ms. Ananya Iyer'), findsOneWidget);

    // Search narrows the list.
    await tester.enterText(find.byType(TextField), 'priya');
    await tester.pumpAndSettle();
    expect(find.text('1 of 6 customers'), findsOneWidget);
    expect(find.text('Ms. Priya Sharma'), findsOneWidget);
    expect(find.text('Mr. Rajesh Kumar'), findsNothing);
  });

  testWidgets('Customer row opens preview; kebab delete returns to list', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Customers'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mr. Rajesh Kumar'));
    await tester.pumpAndSettle();
    // Header is the back icon + kebab row; the name lives in the gradient
    // card header next to an Avatar lg, with the age-group pill below it.
    expect(find.byTooltip('Back to Customers'), findsOneWidget);
    expect(find.text('Mr. Rajesh Kumar'), findsOneWidget);
    expect(find.byType(Avatar), findsOneWidget);
    expect(find.text('Adult'), findsOneWidget); // age-group pill
    expect(find.text('Customer preview'), findsNothing);
    expect(find.text('42 MG Road, Bangalore'), findsOneWidget);

    // Delete via kebab menu.
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('5 of 5 customers'), findsOneWidget);
    expect(find.text('Mr. Rajesh Kumar'), findsNothing);
  });

  testWidgets('Add customer form validates required fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Customers'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add customer'));
    await tester.pumpAndSettle();
    expect(find.text('Add Customer'), findsOneWidget);

    // Submit empty form — required validators block saving.
    // The button is below the fold on the 800x600 test surface.
    await tester.ensureVisible(find.text('Save Customer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Customer'));
    await tester.pumpAndSettle();
    expect(find.text('This field is required'), findsWidgets);
    expect(find.text('Add Customer'), findsOneWidget); // still on the form
  });

  testWidgets('Consultants page shows role badges and INR fees', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Consultants'));
    await tester.pumpAndSettle();

    expect(find.text('5 of 5 consultants'), findsOneWidget);
    expect(find.text('Dr. Vikram Singh'), findsOneWidget);
    expect(find.text('Ophthalmologist'), findsWidgets);
    expect(find.text('₹1,500'), findsOneWidget);
    expect(find.text('₹2,000'), findsOneWidget);
  });

  testWidgets('Navigation provider resets overlays on page change', (
    WidgetTester tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(appNavProvider.notifier);

    notifier.navigate(PageId.customers);
    notifier.openForm(EntityKind.customer);
    expect(container.read(appNavProvider).formScreen, isNotNull);

    notifier.navigate(PageId.consultants);
    final nav = container.read(appNavProvider);
    expect(nav.activePage, PageId.consultants);
    expect(nav.formScreen, isNull);
    expect(nav.preview, isNull);
  });

  testWidgets('Saving a new customer adds it to the list', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Customers'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add customer'));
    await tester.pumpAndSettle();

    // Field order: First Name, Last Name, Phone 1, Phone 2, Email, Address.
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Test');
    await tester.enterText(fields.at(1), 'User');
    await tester.enterText(fields.at(2), '+91 90000 00000');

    await tester.ensureVisible(find.text('Save Customer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Customer'));
    await tester.pumpAndSettle();

    expect(find.text('7 of 7 customers'), findsOneWidget);
    // The new row is below the fold — ListView.builder builds lazily, and
    // the avatar rows are taller than the old text-only rows.
    await tester.drag(
      find.descendant(
        of: find.byType(CustomerTable),
        matching: find.byType(ListView),
      ),
      const Offset(0, -1000),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(find.text('Mr. Test User'), findsOneWidget);
  });

  testWidgets('Editing a consultant saves changes back to the list', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Consultants'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dr. Meera Nair'));
    await tester.pumpAndSettle();
    // Back icon + kebab row on top; the name and role badge live in the
    // gradient card header (Avatar lg + name + RoleBadge).
    expect(find.byTooltip('Back to Consultants'), findsOneWidget);
    expect(find.text('Dr. Meera Nair'), findsOneWidget);
    expect(find.text('Optometrist'), findsOneWidget);
    expect(find.text('Consultant preview'), findsNothing);
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Consultant'), findsOneWidget);

    // Field order: First Name, Last Name, Fees, Phone 1, Phone 2, ...
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(1), 'Nair-Kapoor');

    // Unfocus first: a focused field scrolls itself back into view during
    // pumpAndSettle, undoing ensureVisible.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save Changes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Dr. Meera Nair-Kapoor'), findsOneWidget);
    expect(find.text('5 of 5 consultants'), findsOneWidget);
  });

  testWidgets('Mobile layout navigates via the bottom nav, not a sidebar', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // No sidebar on phone widths; the bottom nav carries the primary
    // destinations directly.
    expect(find.text('v1.0.0'), findsNothing);
    expect(find.byTooltip('Go to Dashboard'), findsOneWidget);
    expect(find.byTooltip('Go to Orders'), findsOneWidget);
    expect(find.byTooltip('Go to Customers'), findsOneWidget);
    expect(find.byTooltip('More destinations'), findsOneWidget);

    await tester.tap(find.byTooltip('Go to Customers'));
    await tester.pumpAndSettle();
    expect(find.text('6 of 6 customers'), findsOneWidget);

    // The remaining destinations live in the More sheet.
    await tester.tap(find.byTooltip('More destinations'));
    await tester.pumpAndSettle();
    expect(find.text('Products'), findsOneWidget);
    expect(find.text('Consultants'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Products'));
    await tester.pumpAndSettle();
    expect(find.text('5 of 5 frames'), findsOneWidget);
  });

  testWidgets('Mobile customers list renders cards instead of the table', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Go to Customers'));
    await tester.pumpAndSettle();

    // No table header row on phones; customers appear as cards with an
    // avatar, the name, a "gender, ageGroup" line, and phone 1.
    expect(find.text('Age Group'), findsNothing);
    expect(find.byType(Avatar), findsWidgets);
    expect(find.text('Mr. Rajesh Kumar'), findsOneWidget);
    expect(find.text('Male, Adult'), findsOneWidget);
  });

  testWidgets('Mobile add-customer form saves in a single column', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Go to Customers'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add customer'));
    await tester.pumpAndSettle();
    expect(find.text('Add Customer'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Mobile');
    await tester.enterText(fields.at(1), 'User');
    await tester.enterText(fields.at(2), '+91 90000 11111');

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save Customer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Customer'));
    await tester.pumpAndSettle();

    expect(find.text('7 of 7 customers'), findsOneWidget);
    // The new card is below the fold — ListView.builder builds lazily,
    // so drag the list down before looking for its text.
    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();
    expect(find.text('Mr. Mobile User'), findsOneWidget);
  });
}
