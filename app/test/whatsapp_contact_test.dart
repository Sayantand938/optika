import 'package:app/forms/person_form_controller.dart';
import 'package:app/forms/person_form_fields.dart';
import 'package:app/utils/contact_actions.dart';
import 'package:app/widgets/kebab_menu.dart';
import 'package:app/widgets/whatsapp_toggle.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Tests for the WhatsApp-active phone flags (docs/features/
/// whatsapp_contact.md): inline form toggles, preview kebab entries,
/// and the contact-action URI logic.
void main() {
  group('contact action logic', () {
    const phones = (
      phone1: '+91 98765 43210',
      phone2: '+91 91234 56780',
      phone1HasWhatsapp: false,
      phone2HasWhatsapp: false,
    );

    test('whatsappDigits strips everything but digits', () {
      expect(whatsappDigits('+91 98765-43210'), '919876543210');
    });

    test('whatsappUri builds a wa.me link with optional text', () {
      expect(
        whatsappUri('+91 98765 43210').toString(),
        'https://wa.me/919876543210',
      );
      expect(
        whatsappUri('+91 98765 43210', text: 'Hi there').toString(),
        'https://wa.me/919876543210?text=Hi%20there',
      );
    });

    test('callUri builds a tel: link with spaces and dashes stripped', () {
      expect(callUri('+91 98765-43210').toString(), 'tel:+919876543210');
    });

    test('whatsappTarget prefers phone1, falls back to flagged phone2', () {
      expect(whatsappTarget(phones), isNull);
      expect(
        whatsappTarget((phone1: phones.phone1, phone2: phones.phone2,
            phone1HasWhatsapp: true, phone2HasWhatsapp: false)),
        phones.phone1,
      );
      expect(
        whatsappTarget((phone1: phones.phone1, phone2: phones.phone2,
            phone1HasWhatsapp: false, phone2HasWhatsapp: true)),
        phones.phone2,
      );
      expect(
        whatsappTarget((phone1: phones.phone1, phone2: phones.phone2,
            phone1HasWhatsapp: true, phone2HasWhatsapp: true)),
        phones.phone1,
      );
    });

    test('menu items: Call always, WhatsApp only when flagged', () {
      expect(contactMenuItems(phones), hasLength(1)); // Call only
      final flagged = contactMenuItems((
        phone1: phones.phone1,
        phone2: phones.phone2,
        phone1HasWhatsapp: true,
        phone2HasWhatsapp: false,
      ));
      expect(flagged, hasLength(2));
    });
  });

  group('WhatsappToggle in the person form', () {
    testWidgets('tapping the phone-1 toggle flips the controller flag', (
      tester,
    ) async {
      final controller = PersonFormController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: PersonFormFields(
                controller: controller,
                firstNameHint: 'First',
                lastNameHint: 'Last',
                phone1Hint: 'Phone 1',
                phone2Hint: 'Phone 2',
                emailHint: 'Email',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(WhatsappToggle), findsNWidgets(2));
      expect(controller.phone1HasWhatsapp, isFalse);

      await tester.tap(find.byType(WhatsappToggle).first);
      await tester.pumpAndSettle();
      expect(controller.phone1HasWhatsapp, isTrue);
      expect(controller.phone2HasWhatsapp, isFalse);
    });

    testWidgets('phone-2 toggle refuses to flag an empty number', (
      tester,
    ) async {
      final controller = PersonFormController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: PersonFormFields(
                controller: controller,
                firstNameHint: 'First',
                lastNameHint: 'Last',
                phone1Hint: 'Phone 1',
                phone2Hint: 'Phone 2',
                emailHint: 'Email',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Phone 2 is empty: the toggle must not engage.
      await tester.tap(find.byType(WhatsappToggle).last);
      await tester.pumpAndSettle();
      expect(controller.phone2HasWhatsapp, isFalse);

      // With a number entered, it engages.
      controller.phone2.text = '+91 90000 00000';
      await tester.tap(find.byType(WhatsappToggle).last);
      await tester.pumpAndSettle();
      expect(controller.phone2HasWhatsapp, isTrue);
    });
  });

  group('KebabMenu extra items', () {
    testWidgets('extra items render and route to onExtraSelected', (
      tester,
      ) async {
      String? selected;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: KebabMenu(
                onDelete: () {},
                extraItems: contactMenuItems((
                  phone1: '+91 98765 43210',
                  phone2: null,
                  phone1HasWhatsapp: true,
                  phone2HasWhatsapp: false,
                )),
                onExtraSelected: (value) => selected = value,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byTooltip('More actions'));
      await tester.pumpAndSettle();

      // WhatsApp item carries the target number; Call is always present.
      expect(find.text('WhatsApp +91 98765 43210'), findsOneWidget);
      expect(find.text('Call +91 98765 43210'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      expect(find.text('Edit'), findsNothing); // no onEdit given

      await tester.tap(find.text('Call +91 98765 43210'));
      await tester.pumpAndSettle();
      expect(selected, 'call');
    });
  });
}
