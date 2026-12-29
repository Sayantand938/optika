import '../models/auth_session.dart';

/// Authentication contract — implemented app-side against Supabase
/// Auth (GoTrue) and by in-memory fakes in tests. The engine stays
/// persistence-agnostic (AGENTS.md Rule 1): no SDK types here.
abstract interface class AuthRepository {
  /// Broadcasts the session; null when signed out. Emits the current
  /// value immediately on listen (after any persisted session has
  /// been restored).
  Stream<AuthSession?> get authStateChanges;

  /// The current session, or null when signed out.
  Future<AuthSession?> get currentSession;

  /// Signs in with email + password. Throws [ValidationException]
  /// with a clean, user-facing message on invalid credentials or
  /// network failure (Rule 6: engine throws, the UI displays).
  Future<AuthSession> signInWithPassword(String email, String password);

  /// Signs out and clears any persisted session.
  Future<void> signOut();
}
