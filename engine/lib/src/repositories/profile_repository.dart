import '../models/user_profile.dart';

/// Profile contract — resolves an auth user's [UserProfile] (their
/// role). Implemented app-side against public.profiles and by
/// in-memory fakes in tests.
abstract interface class ProfileRepository {
  /// The profile for the given auth user id, or null when the user
  /// has no profile row.
  Future<UserProfile?> getProfile(String userId);
}
