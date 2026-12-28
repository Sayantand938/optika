import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase/supabase.dart';

import '../config/supabase_config.dart';

/// The app's direct Supabase connection, or null when no config was
/// provided at build time (--dart-define, see [SupabaseConfig]).
///
/// The Flutter app talks to Supabase directly — it never calls the
/// server HTTP API (project AGENTS.md). When this is null, the
/// repository providers fall back to their in-memory implementations
/// (used by tests and config-free design-time runs).
final supabaseClientProvider = Provider<SupabaseClient?>((ref) {
  if (!SupabaseConfig.isConfigured) return null;
  return SupabaseClient(SupabaseConfig.url, SupabaseConfig.publishableKey);
});
