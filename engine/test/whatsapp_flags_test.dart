import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// WhatsApp-active flags on person phone numbers (docs/features/
/// whatsapp_contact.md): each of phone1/phone2 carries its own flag,
/// defaulting to false so existing records and call sites are unaffected.
void main() {
  CustomerDraft baseCustomerDraft() => const CustomerDraft(
        salutation: 'Mr.',
        firstName: 'Rajesh',
        lastName: 'Kumar',
        gender: 'Male',
        ageGroup: 'Adult',
        phone1: '+91 98765 43210',
      );

  ConsultantDraft baseConsultantDraft() => const ConsultantDraft(
        salutation: 'Dr.',
        firstName: 'Amit',
        lastName: 'Patel',
        gender: 'Male',
        role: 'Optometrist',
        phone1: '+91 98765 22222',
        fees: 500,
      );

  group('WhatsApp flags', () {
    test('default to false on models and drafts', () {
      final customer = Customer(
        id: 'c1',
        salutation: 'Mr.',
        firstName: 'Rajesh',
        lastName: 'Kumar',
        gender: 'Male',
        ageGroup: 'Adult',
        phone1: '+91 98765 43210',
      );
      expect(customer.phone1HasWhatsapp, isFalse);
      expect(customer.phone2HasWhatsapp, isFalse);
      expect(baseCustomerDraft().phone1HasWhatsapp, isFalse);
      expect(baseConsultantDraft().phone2HasWhatsapp, isFalse);
    });

    test('carry explicit values through model and draft', () {
      final draft = CustomerDraft(
        salutation: 'Mr.',
        firstName: 'Rajesh',
        lastName: 'Kumar',
        gender: 'Male',
        ageGroup: 'Adult',
        phone1: '+91 98765 43210',
        phone2: '+91 91234 56780',
        phone1HasWhatsapp: true,
        phone2HasWhatsapp: true,
      );
      expect(draft.phone1HasWhatsapp, isTrue);
      expect(draft.phone2HasWhatsapp, isTrue);
      draft.validate(); // must not throw

      final consultant = Consultant(
        id: 'k1',
        salutation: 'Dr.',
        firstName: 'Amit',
        lastName: 'Patel',
        gender: 'Male',
        role: 'Optometrist',
        phone1: '+91 98765 22222',
        phone1HasWhatsapp: true,
        fees: 500,
      );
      expect(consultant.phone1HasWhatsapp, isTrue);
      expect(consultant.phone2HasWhatsapp, isFalse);
    });

    test('phone2 flagged WhatsApp-active requires a phone2 number', () {
      final draft = CustomerDraft(
        salutation: 'Mr.',
        firstName: 'Rajesh',
        lastName: 'Kumar',
        gender: 'Male',
        ageGroup: 'Adult',
        phone1: '+91 98765 43210',
        phone2HasWhatsapp: true,
      );
      expect(
        draft.validate,
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('phone2'),
          ),
        ),
      );
    });

    test('phone2 flag with a number validates fine', () {
      final draft = ConsultantDraft(
        salutation: 'Dr.',
        firstName: 'Amit',
        lastName: 'Patel',
        gender: 'Male',
        role: 'Optometrist',
        phone1: '+91 98765 22222',
        phone2: '+91 90000 00000',
        phone2HasWhatsapp: true,
        fees: 500,
      );
      expect(draft.validate, returnsNormally);
    });
  });
}
