import 'package:engine/engine.dart';
import 'package:supabase/supabase.dart';

import 'postgrest_errors.dart';
import 'supabase_mappers.dart';

/// Supabase-backed [ProfileRepository] — resolves a user's role from
/// public.profiles (migration 20261229180000_auth_profiles_and_rls_flip).
class SupabaseProfileRepository implements ProfileRepository {
  static const _table = 'profiles';

  final SupabaseClient _client;

  SupabaseProfileRepository(this._client);

  @override
  Future<UserProfile?> getProfile(String userId) async {
    try {
      final row = await _client
          .from(_table)
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (row == null) return null;
      return userProfileFromRow(row);
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }
}
