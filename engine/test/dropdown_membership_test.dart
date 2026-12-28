import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Tests for requireDropdownMembership — the repository-layer check
/// that replaces the dropped CHECK constraints (docs/features/
/// dropdown_management.md).
void main() {

  group('requireDropdownMembership', () {
    final effective = {
      'gender': ['Male', 'Female', 'Other'],
      'role': ['Optometrist', 'Ophthalmologist'],
    };

    test('accepts labels that are in the effective list', () {
      expect(
        () => requireDropdownMembership(effective, {
          'gender': 'Female',
          'role': 'Optometrist',
        }),
        returnsNormally,
      );
    });

    test('rejects a label outside the effective list', () {
      expect(
        () => requireDropdownMembership(effective, {'gender': 'Alien'}),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.message,
            'message',
            contains('gender="Alien"'),
          ),
        ),
      );
    });

    test('rejects every invalid field and names them all', () {
      expect(
        () => requireDropdownMembership(effective, {
          'gender': 'Alien',
          'role': 'Surgeon',
        }),
        throwsA(
          isA<ValidationException>()
              .having((e) => e.message, 'message', contains('gender="Alien"'))
              .having((e) => e.message, 'message', contains('role="Surgeon"')),
        ),
      );
    });

    test('treats a key with no effective list as rejecting everything', () {
      expect(
        () => requireDropdownMembership(effective, {'warranty': '3M'}),
        throwsA(isA<ValidationException>()),
      );
    });

    test('accepts an empty field map', () {
      expect(
        () => requireDropdownMembership(effective, {}),
        returnsNormally,
      );
    });
  });}
