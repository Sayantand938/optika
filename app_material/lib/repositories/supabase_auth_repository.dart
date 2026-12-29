import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase/supabase.dart';

/// Supabase Auth (GoTrue) implementation of the engine's
/// [AuthRepository] contract. Sessions persist across app restarts:
/// the session JSON is stored in shared_preferences on every auth
/// change and restored via GoTrue's `recoverSession` on startup
/// (which refreshes the token when it has expired).
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client) {
    _ready = _restore();
  }

  static const _sessionKey = 'optika.auth.session';

  final SupabaseClient _client;
  late final Future<void> _ready;

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_sessionKey);
    if (json == null) return;
    try {
      await _client.auth.recoverSession(json);
    } catch (_) {
      // Stale or revoked session — drop it and start signed out.
      await prefs.remove(_sessionKey);
    }
  }

  Future<void> _persist(Session? session) async {
    final prefs = await SharedPreferences.getInstance();
    if (session == null) {
      await prefs.remove(_sessionKey);
    } else {
      await prefs.setString(_sessionKey, jsonEncode(session.toJson()));
    }
  }

  static AuthSession _toSession(Session session) => AuthSession(
        userId: session.user.id,
        email: session.user.email ?? '',
      );

  @override
  Stream<AuthSession?> get authStateChanges async* {
    await _ready;
    await for (final state in _client.auth.onAuthStateChange) {
      final session = state.session;
      await _persist(session);
      yield session == null ? null : _toSession(session);
    }
  }

  @override
  Future<AuthSession?> get currentSession async {
    await _ready;
    final session = _client.auth.currentSession;
    return session == null ? null : _toSession(session);
  }

  @override
  Future<AuthSession> signInWithPassword(
    String email,
    String password,
  ) async {
    await _ready;
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final session = response.session;
      if (session == null) {
        throw ValidationException('Sign-in failed — please try again');
      }
      await _persist(session);
      return _toSession(session);
    } on AuthException catch (e) {
      throw ValidationException(_cleanMessage(e));
    }
  }

  /// Maps GoTrue's technical messages to clean user-facing ones
  /// (Rule 6: never show raw error details to end users).
  static String _cleanMessage(AuthException e) {
    final message = e.message.toLowerCase();
    if (message.contains('invalid login credentials') ||
        message.contains('invalid credentials')) {
      return 'Invalid email or password';
    }
    if (message.contains('email not confirmed')) {
      return 'Please confirm your email first';
    }
    return 'Sign-in failed — check your connection and try again';
  }

  @override
  Future<void> signOut() async {
    await _ready;
    await _client.auth.signOut();
    await _persist(null);
  }
}
