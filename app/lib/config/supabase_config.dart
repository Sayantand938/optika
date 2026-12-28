/// Supabase connection settings for the Flutter app, injected at build
/// time via --dart-define:
///
///   flutter run \
///     --dart-define=SUPABASE_URL=https://PROJECT_REF.supabase.co \
///     --dart-define=SUPABASE_PUBLISHABLE_KEY=PUBLISHABLE_KEY
///
/// The publishable (anon) key is designed to ship inside client
/// binaries — it is safe to embed. NEVER embed the service_role key.
///
/// The app talks to Supabase directly and never calls the server HTTP
/// API (project AGENTS.md: "Flutter uses the engine, never the server").
/// When no config is provided, repository providers fall back to their
/// in-memory implementations (tests, design-time runs).
abstract final class SupabaseConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}
