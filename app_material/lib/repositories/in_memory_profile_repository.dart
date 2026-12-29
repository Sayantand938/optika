import 'package:engine/engine.dart';

/// In-memory [ProfileRepository] fake — widget tests and config-free
/// design runs. Seeded with the profiles keyed by user id.
class InMemoryProfileRepository implements ProfileRepository {
  InMemoryProfileRepository({List<UserProfile>? seed})
      : _profiles = {
          for (final p in seed ?? const <UserProfile>[]) p.id: p,
        };

  final Map<String, UserProfile> _profiles;

  @override
  Future<UserProfile?> getProfile(String userId) async =>
      _profiles[userId];
}
