import 'dart:async';

import 'package:engine/engine.dart';

/// In-memory [AuthRepository] fake — widget tests and config-free
/// design runs. Seeded with email → (password, userId) credentials;
/// sign-in against anything else throws the same clean
/// [ValidationException] the Supabase implementation produces.
class InMemoryAuthRepository implements AuthRepository {
  InMemoryAuthRepository({
    Map<String, ({String password, String userId})>? users,
    this.session,
  }) : _users = users ?? const {};

  final Map<String, ({String password, String userId})> _users;
  AuthSession? session;
  final _controller = StreamController<AuthSession?>.broadcast();

  @override
  Stream<AuthSession?> get authStateChanges async* {
    yield session;
    yield* _controller.stream;
  }

  @override
  Future<AuthSession?> get currentSession async => session;

  @override
  Future<AuthSession> signInWithPassword(
    String email,
    String password,
  ) async {
    final entry = _users[email.trim()];
    if (entry == null || entry.password != password) {
      throw ValidationException('Invalid email or password');
    }
    final created = AuthSession(
      userId: entry.userId,
      email: email.trim(),
    );
    session = created;
    _controller.add(created);
    return created;
  }

  @override
  Future<void> signOut() async {
    session = null;
    _controller.add(null);
  }
}
