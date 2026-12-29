import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/in_memory_auth_repository.dart';
import '../repositories/in_memory_profile_repository.dart';
import '../repositories/supabase_auth_repository.dart';
import '../repositories/supabase_profile_repository.dart';
import 'supabase_client_provider.dart';

/// Auth + profile repository providers — Supabase direct when
/// configured (--dart-define), in-memory fakes otherwise (tests,
/// design-time runs) — the same pattern as the data repositories.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client != null) return SupabaseAuthRepository(client);
  return InMemoryAuthRepository();
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client != null) return SupabaseProfileRepository(client);
  return InMemoryProfileRepository();
});

/// Whether the app requires sign-in — true when Supabase is
/// configured. Kept separate from [supabaseClientProvider] so tests
/// can enable the gate without switching the data repositories to
/// their Supabase implementations.
final authRequiredProvider = Provider<bool>(
  (ref) => ref.watch(supabaseClientProvider) != null,
);

/// The session stream — null when signed out. Config-free runs never
/// watch this (the auth gate passes straight to the shell).
final authStateProvider = StreamProvider<AuthSession?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges,
);

/// The signed-in user's profile (their role); null when signed out,
/// while loading, or when the user has no profile row.
final currentProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final session = ref.watch(authStateProvider).asData?.value;
  if (session == null) return null;
  return ref.watch(profileRepositoryProvider).getProfile(session.userId);
});

/// The signed-in user's role; null while unknown. The shell treats
/// null as full access so a slow profile fetch never locks the UI —
/// staff restrictions apply once the role is known.
final currentRoleProvider = Provider<AppRole?>(
  (ref) => ref.watch(currentProfileProvider).asData?.value?.role,
);
