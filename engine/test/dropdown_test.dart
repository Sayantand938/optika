import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Tests for the manageable-dropdown catalog (docs/features/
/// dropdown_management.md): the 17 keys, their default label lists
/// (fallback + seed data), and label validation.
void main() {
  group('DropdownCatalog', () {
    test('exposes exactly the 17 manageable dropdowns', () {
      expect(DropdownCatalog.keys, hasLength(17));
      expect(DropdownCatalog.keys, containsAll([
        'salutation',
        'gender',
        'age_group',
        'role',
        'frame_size',
        'frame_category',
        'frame_material',
        'frame_shape',
        'frame_color',
        'warranty',
        'lens_type',
        'lens_material',
        'lens_coating',
        'lens_index',
        'order_priority',
        'payment_method',
        'appointment_time_slot',
      ]));
    });

    test('every key has a display name and a non-empty default list', () {
      for (final key in DropdownCatalog.keys) {
        expect(DropdownCatalog.displayName(key), isNotEmpty);
        expect(DropdownCatalog.defaultsFor(key), isNotEmpty);
        expect(DropdownCatalog.isValidKey(key), isTrue);
      }
    });

    test('default labels match the pre-migration hardcoded lists', () {
      expect(DropdownCatalog.defaultsFor('salutation'),
          ['Mr.', 'Ms.', 'Mrs.', 'Dr.']);
      expect(DropdownCatalog.defaultsFor('gender'),
          ['Male', 'Female', 'Other']);
      expect(DropdownCatalog.defaultsFor('age_group'),
          ['Child', 'Teen', 'Adult', 'Senior']);
      expect(DropdownCatalog.defaultsFor('role'),
          ['Optometrist', 'Ophthalmologist']);
      expect(DropdownCatalog.defaultsFor('frame_size'),
          ['Small', 'Medium', 'Large', 'Oversized']);
      expect(DropdownCatalog.defaultsFor('frame_category'),
          ['Frame', 'Sunglass']);
      expect(DropdownCatalog.defaultsFor('frame_material'),
          ['Plastic', 'TR90', 'SHELL']);
      expect(DropdownCatalog.defaultsFor('frame_shape'),
          ['Square', 'Round', 'Hexa', 'Cat Eye']);
      expect(DropdownCatalog.defaultsFor('frame_color'),
          ['Red', 'Green', 'Blue']);
      expect(DropdownCatalog.defaultsFor('warranty'),
          ['3M', '6M', '1Y', '1.5Y']);
      expect(DropdownCatalog.defaultsFor('lens_type'),
          ['Single Vision', 'Bifocal', 'Progressive']);
      expect(DropdownCatalog.defaultsFor('lens_material'), [
        'Blue Cut',
        'Blue Cut PG',
        'Hard Coat',
        'Photochromatic',
      ]);
      expect(DropdownCatalog.defaultsFor('lens_coating'), ['Blue', 'Green']);
      expect(DropdownCatalog.defaultsFor('lens_index'),
          ['1.56', '1.61', '1.67', '1.74']);
      expect(DropdownCatalog.defaultsFor('order_priority'),
          ['normal', 'urgent']);
      expect(DropdownCatalog.defaultsFor('payment_method'),
          ['cash', 'upi', 'card']);
    });

    test('groups cover every key exactly once', () {
      final grouped = DropdownCatalog.groups.values.expand((k) => k).toList();
      expect(grouped, hasLength(DropdownCatalog.keys.length));
      expect(grouped.toSet(), DropdownCatalog.keys.toSet());
      expect(
        DropdownCatalog.groups.keys,
        ['Customers', 'Consultants', 'Frames', 'Lenses', 'Orders', 'Appointments'],
      );
    });

    test('unknown keys are handled gracefully', () {
      expect(DropdownCatalog.isValidKey('nope'), isFalse);
      expect(DropdownCatalog.defaultsFor('nope'), isEmpty);
      expect(DropdownCatalog.displayName('nope'), 'nope');
    });

    test('defaultsFor returns an unmodifiable list', () {
      expect(
        () => DropdownCatalog.defaultsFor('gender').add('X'),
        throwsA(isA<UnsupportedError>()),
      );
    });
  });

  group('DropdownCatalog.requireValidLabel', () {
    test('accepts a plain label', () {
      expect(() => DropdownCatalog.requireValidLabel('Mx.'), returnsNormally);
    });

    test('rejects empty and whitespace-only labels', () {
      expect(
        () => DropdownCatalog.requireValidLabel(''),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => DropdownCatalog.requireValidLabel('   '),
        throwsA(isA<ValidationException>()),
      );
    });

    test('rejects labels with outer spaces', () {
      expect(
        () => DropdownCatalog.requireValidLabel(' Mr.'),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => DropdownCatalog.requireValidLabel('Mr. '),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('DropdownOption', () {
    test('holds key, label, and sort order', () {
      const option = DropdownOption(key: 'gender', label: 'Other', sortOrder: 3);
      expect(option.key, 'gender');
      expect(option.label, 'Other');
      expect(option.sortOrder, 3);
      expect(const DropdownOption(key: 'gender', label: 'Male').sortOrder, 0);
    });
  });

  group('draft label validation (managed dropdown fields)', () {
    CustomerDraft validCustomer() => const CustomerDraft(
          salutation: 'Mr.',
          firstName: 'Rajesh',
          lastName: 'Kumar',
          gender: 'Male',
          ageGroup: 'Adult',
          phone1: '+91 98765 43210',
        );

    test('customer draft rejects empty dropdown labels', () {
      expect(
        () => CustomerDraft(
          salutation: '',
          firstName: 'Rajesh',
          lastName: 'Kumar',
          gender: 'Male',
          ageGroup: 'Adult',
          phone1: '+91 98765 43210',
        ).validate(),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => CustomerDraft(
          salutation: 'Mr.',
          firstName: 'Rajesh',
          lastName: 'Kumar',
          gender: ' ',
          ageGroup: 'Adult',
          phone1: '+91 98765 43210',
        ).validate(),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => CustomerDraft(
          salutation: 'Mr.',
          firstName: 'Rajesh',
          lastName: 'Kumar',
          gender: 'Male',
          ageGroup: '',
          phone1: '+91 98765 43210',
        ).validate(),
        throwsA(isA<ValidationException>()),
      );
      expect(validCustomer().validate, returnsNormally);
    });

    test('consultant draft rejects an empty role', () {
      expect(
        () => const ConsultantDraft(
          salutation: 'Dr.',
          firstName: 'Meera',
          lastName: 'Nair',
          gender: 'Female',
          role: '',
          phone1: '+91 98765 11111',
          fees: 500,
        ).validate(),
        throwsA(isA<ValidationException>()),
      );
    });

    test('frame snapshot rejects empty dropdown labels', () {
      expect(
        () => const FrameSnapshot(
          brandName: 'Titan',
          modelCode: 'TT-1024',
          size: 'M',
          frameCategory: 'Frame',
          gender: 'Male',
          frameMaterial: 'TR90',
          frameShape: '',
          frameColor: 'Blue',
          warranty: '1Y',
          mrp: 2500,
          offerPrice: 1999,
          notes: '',
        ).validate(),
        throwsA(isA<ValidationException>()),
      );
    });

    test('lens draft rejects empty dropdown labels', () {
      expect(
        () => const LensDraft(
          brandName: 'Essilor',
          modelCode: 'ES-2000',
          lensType: 'Progressive',
          lensMaterial: '',
          lensCoating: 'Blue',
          lensIndex: '1.61',
          mrp: 4000,
          offerPrice: 3200,
          description: '',
        ).validate(),
        throwsA(isA<ValidationException>()),
      );
    });

    test('order draft rejects an empty priority', () {
      expect(
        () => OrderDraft(
          customerId: 'c1',
          orderDate: DateTime(2026, 1, 1),
          priority: '',
        ).validate(),
        throwsA(isA<ValidationException>()),
      );
    });

    test('billing draft rejects an empty payment method', () {
      expect(
        () => const OrderBillingDraft(
          discount: 0,
          advance: 0,
          paymentMethod: '',
        ).validate(1000),
        throwsA(isA<ValidationException>()),
      );
    });
  });
}
