import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  group('AppRole', () {
    test('parses known labels', () {
      expect(AppRole.fromLabel('owner'), AppRole.owner);
      expect(AppRole.fromLabel('staff'), AppRole.staff);
    });

    test('labels round-trip', () {
      for (final role in AppRole.values) {
        expect(AppRole.fromLabel(role.label), role);
      }
    });

    test('rejects unknown labels', () {
      expect(
        () => AppRole.fromLabel('admin'),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('AuthSession', () {
    test('carries user id and email, never tokens', () {
      const session = AuthSession(
        userId: 'u1',
        email: 'owner@optika.example',
      );
      expect(session.userId, 'u1');
      expect(session.email, 'owner@optika.example');
    });
  });

  group('UserProfile', () {
    test('links a user to their role', () {
      const profile = UserProfile(
        id: 'u1',
        email: 'owner@optika.example',
        role: AppRole.owner,
      );
      expect(profile.id, 'u1');
      expect(profile.role, AppRole.owner);
      expect(profile.role.label, 'owner');
    });
  });
}
