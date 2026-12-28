import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_consultants.dart';
import '../repositories/in_memory_consultant_repository.dart';
import '../repositories/supabase_consultant_repository.dart';
import 'async_value_x.dart';
import 'dropdown_options_provider.dart';
import 'supabase_client_provider.dart';

/// The app-side persistence implementation behind the engine's
/// [ConsultantRepository] contract. The Flutter app imports the engine
/// directly and talks to Supabase itself — it never calls the server
/// HTTP API (project AGENTS.md). When no Supabase config is provided
/// at build time (--dart-define), falls back to the in-memory
/// implementation seeded with mock data (tests, design-time runs).
final consultantRepositoryProvider = Provider<ConsultantRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client != null) {
    return SupabaseConsultantRepository(
      client,
      ref.watch(dropdownOptionRepositoryProvider),
    );
  }
  return InMemoryConsultantRepository(seed: mockConsultants);
});

/// Shared consultant state, loaded and mutated through the engine's
/// [ConsultantRepository] contract (async). Mutations validate through
/// the engine draft and surface ValidationException/NotFoundException.
class ConsultantsNotifier extends AsyncNotifier<List<Consultant>> {
  @override
  Future<List<Consultant>> build() =>
      ref.watch(consultantRepositoryProvider).list();

  List<Consultant> get _current => state.dataOrEmpty;

  Future<void> add(ConsultantDraft draft) async {
    final created = await ref.read(consultantRepositoryProvider).create(draft);
    state = AsyncData([..._current, created]);
  }

  Future<void> replace(String id, ConsultantDraft draft) async {
    final updated = await ref
        .read(consultantRepositoryProvider)
        .update(id, draft);
    state = AsyncData([
      for (final c in _current)
        if (c.id == id) updated else c,
    ]);
  }

  Future<void> remove(String id) async {
    await ref.read(consultantRepositoryProvider).delete(id);
    state = AsyncData(_current.where((c) => c.id != id).toList());
  }
}

final consultantsProvider =
    AsyncNotifierProvider<ConsultantsNotifier, List<Consultant>>(
      ConsultantsNotifier.new,
    );

/// Looks up a single consultant by id; null while loading or when missing.
final consultantByIdProvider = Provider.family<Consultant?, String>((ref, id) {
  final consultants = ref.watch(consultantsProvider).dataOrEmpty;
  for (final c in consultants) {
    if (c.id == id) return c;
  }
  return null;
});
