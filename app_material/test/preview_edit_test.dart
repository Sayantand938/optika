import 'package:app_material/app.dart';
import 'package:app_material/utils/preview_actions.dart';
import 'package:app_material/widgets/hero_card.dart';
import 'package:app_material/widgets/premium_bottom_nav.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'font_loader.dart';

/// Preview + edit tests — list card tap opens the preview, the
/// preview's edit action opens the prefilled form, and saving
/// propagates back through the shared providers to both the preview
/// and the list. Tall viewport so the whole form is built.
void main() {
  setUpAll(loadInterFont);
  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
  }

  Future<void> openDestination(WidgetTester tester, String label) async {
    final inBottomBar = find.descendant(
      of: find.byType(PremiumBottomNav),
      matching: find.text(label),
    );
    if (inBottomBar.evaluate().isNotEmpty) {
      await tester.tap(inBottomBar);
    } else {
      await tester.tap(
        find.descendant(
          of: find.byType(PremiumBottomNav),
          matching: find.text('More'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(label).last);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('customer card opens the preview with detail rows',
      (tester) async {
    await pump(tester);
    await openDestination(tester, 'Customers');

    await tester.tap(find.text('Mr. Rajesh Kumar'));
    await tester.pumpAndSettle();

    // Name in the AppBar title and the header card.
    expect(find.text('Mr. Rajesh Kumar'), findsNWidgets(2));
    expect(find.text('Gender'), findsOneWidget);
    expect(find.text('Age Group'), findsOneWidget);
    expect(find.byTooltip('More actions'), findsOneWidget);
  });

  testWidgets('editing a customer propagates to preview and list',
      (tester) async {
    await pump(tester);
    await openDestination(tester, 'Customers');
    await tester.tap(find.text('Mr. Rajesh Kumar'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Customer'), findsOneWidget);
    final fields = find.byType(TextFormField);
    final firstName =
        tester.widget<TextFormField>(fields.at(0)).controller!;
    expect(firstName.text, 'Rajesh'); // prefilled

    await tester.enterText(fields.at(0), 'Raj');
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    // Back on the preview, now showing the updated name.
    expect(find.text('Mr. Raj Kumar'), findsNWidgets(2));

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Mr. Raj Kumar'), findsOneWidget);
    expect(find.text('6 of 6 customers'), findsOneWidget);
  });

  testWidgets('consultant preview shows role and fees; edit saves',
      (tester) async {
    await pump(tester);
    await openDestination(tester, 'Consultants');

    await tester.tap(find.text('Dr. Vikram Singh'));
    await tester.pumpAndSettle();

    expect(find.text('Dr. Vikram Singh'), findsNWidgets(2));
    expect(find.text('Fees'), findsOneWidget);
    expect(find.text('Ophthalmologist'), findsWidgets);

    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Consultant'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(2), '2000'); // fees
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('₹2,000'), findsOneWidget);
  });

  testWidgets('preview hero card has a gradient and dot grid pattern',
      (tester) async {
    await pump(tester);
    await openDestination(tester, 'Customers');
    await tester.tap(find.text('Mr. Rajesh Kumar'));
    await tester.pumpAndSettle();

    expect(find.byType(HeroCard), findsOneWidget);
    final gradientBox = find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).gradient != null,
    );
    expect(gradientBox, findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(HeroCard),
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter != null,
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('inline WhatsApp toggle marks the phone; icon in preview',
      (tester) async {
    await pump(tester);
    await openDestination(tester, 'Customers');
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Anita');
    await tester.enterText(fields.at(1), 'Desai');
    await tester.enterText(fields.at(2), '+91 90000 33333');

    // Tap the inline WhatsApp icon inside the Phone 1 field.
    await tester.tap(find.byTooltip('WhatsApp').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save Customer'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mr. Anita Desai'));
    await tester.pumpAndSettle();
    expect(find.byType(FaIcon), findsOneWidget); // preview icon
  });

  testWidgets('kebab menu lists all four actions', (tester) async {
    await pump(tester);
    await openDestination(tester, 'Customers');
    await tester.tap(find.text('Mr. Rajesh Kumar'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();

    expect(find.text('Edit'), findsOneWidget);
    expect(
      find.widgetWithText(PopupMenuItem<String>, 'WhatsApp'),
      findsOneWidget,
    );
    expect(find.text('Call'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
  });

  testWidgets('whatsapp menu item follows the phone flags',
      (tester) async {
    await pump(tester);
    await openDestination(tester, 'Customers');

    // Rajesh has WhatsApp on phone 1 (mock data) — item enabled.
    await tester.tap(find.text('Mr. Rajesh Kumar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    var item = tester.widget<PopupMenuItem<String>>(
      find.widgetWithText(PopupMenuItem<String>, 'WhatsApp'),
    );
    expect(item.enabled, isTrue);

    // Dismiss the menu via its barrier, then check Priya (no flag).
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ms. Priya Sharma'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    item = tester.widget<PopupMenuItem<String>>(
      find.widgetWithText(PopupMenuItem<String>, 'WhatsApp'),
    );
    expect(item.enabled, isFalse);
  });

  testWidgets('delete via kebab menu confirms and removes',
      (tester) async {
    await pump(tester);
    await openDestination(tester, 'Customers');
    await tester.tap(find.text('Mr. Rajesh Kumar'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete?'), findsOneWidget);
    await tester.tap(find.text('Delete')); // dialog confirm button
    await tester.pumpAndSettle();

    expect(find.text('5 of 5 customers'), findsOneWidget);
    expect(find.text('Mr. Rajesh Kumar'), findsNothing);
    expect(find.text('Customer deleted'), findsOneWidget);
  });

  testWidgets('call and whatsapp actions snack when launch fails',
      (tester) async {
    // Stub the external launcher: the real platform channel is slow
    // and unavailable under flutter test.
    final original = externalLauncher;
    externalLauncher = (_) async => false;
    addTearDown(() => externalLauncher = original);

    await pump(tester);
    await openDestination(tester, 'Customers');
    await tester.tap(find.text('Mr. Rajesh Kumar'));
    await tester.pumpAndSettle();

    // Call: no phone app under flutter test -> snack.
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Call'));
    await tester.pumpAndSettle();
    expect(find.text('Could not open Phone'), findsOneWidget);

    // WhatsApp: Rajesh's phone 1 is WhatsApp-active -> wa.me launch
    // also fails under test -> snack.
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PopupMenuItem<String>, 'WhatsApp'));
    await tester.pumpAndSettle();
    expect(find.text('Could not open WhatsApp'), findsOneWidget);
  });
}
