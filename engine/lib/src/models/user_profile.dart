import 'app_role.dart';

/// The app-side profile row (public.profiles): links an auth user to
/// their [AppRole]. Created automatically on signup (staff by
/// default); the owner promotes accounts via SQL/dashboard.
class UserProfile {
  final String id;
  final String email;
  final AppRole role;

  const UserProfile({
    required this.id,
    required this.email,
    required this.role,
  });
}
