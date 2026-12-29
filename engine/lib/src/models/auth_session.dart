/// A signed-in user's session — the app-side view of a Supabase Auth
/// session. Deliberately carries no tokens: those stay inside the
/// auth client; the app only ever sees the user id and email.
class AuthSession {
  final String userId;
  final String email;

  const AuthSession({required this.userId, required this.email});
}
