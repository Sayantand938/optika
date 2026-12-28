import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_lenses.dart';
import '../repositories/in_memory_lens_repository.dart';
import '../repositories/supabase_lens_repository.dart';
import 'async_value_x.dart';
import 'dropdown_options_provider.dart';
import 'supabase_client_provider.dart';

/// The app-side persistence implementation behind the engine's
/// [LensRepository] contract. The Flutter app imports the engine
/// directly and talks to Supabase itself — it never calls the server
/// HTTP API (project AGENTS.md). When no Supabase config is provided
/// at build time (--dart-define), falls back to the in-memory
/// implementation seeded with mock data (tests, design-time runs).
final lensRepositoryProvider = Provider<LensRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client != null) {
    return SupabaseLensRepository(
      client,
      ref.watch(dropdownOptionRepositoryProvider),
    );
  }
  return InMemoryLensRepository(seed: mockLenses);
});

/// Shared lens state, loaded and mutated through the engine's
/// [LensRepository] contract (async). Mutations validate through
/// the engine draft and surface ValidationException/NotFoundException.
class LensesNotifier extends AsyncNotifier<List<Lens>> {
  @override
  Future<List<Lens>> build() => ref.watch(lensRepositoryProvider).list();

  List<Lens> get _current => state.dataOrEmpty;

  Future<void> add(LensDraft draft) async {
    final created = await ref.read(lensRepositoryProvider).create(draft);
    state = AsyncData([..._current, created]);
  }

  Future<void> replace(String id, LensDraft draft) async {
    final updated = await ref.read(lensRepositoryProvider).update(id, draft);
    state = AsyncData([
      for (final l in _current)
        if (l.id == id) updated else l,
    ]);
  }

  Future<void> remove(String id) async {
    await ref.read(lensRepositoryProvider).delete(id);
    state = AsyncData(_current.where((l) => l.id != id).toList());
  }
}

final lensesProvider = AsyncNotifierProvider<LensesNotifier, List<Lens>>(
  LensesNotifier.new,
);

/// Looks up a single lens by id; null while loading or when missing.
final lensByIdProvider = Provider.family<Lens?, String>((ref, id) {
  final lenses = ref.watch(lensesProvider).dataOrEmpty;
  for (final l in lenses) {
    if (l.id == id) return l;
  }
  return null;
});
