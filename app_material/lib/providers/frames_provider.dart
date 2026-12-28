import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_frames.dart';
import '../repositories/in_memory_frame_repository.dart';
import '../repositories/supabase_frame_repository.dart';
import 'async_value_x.dart';
import 'dropdown_options_provider.dart';
import 'supabase_client_provider.dart';

/// The app-side persistence implementation behind the engine's
/// [FrameRepository] contract. The Flutter app imports the engine
/// directly and talks to Supabase itself — it never calls the server
/// HTTP API (project AGENTS.md). When no Supabase config is provided
/// at build time (--dart-define), falls back to the in-memory
/// implementation seeded with mock data (tests, design-time runs).
final frameRepositoryProvider = Provider<FrameRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client != null) {
    return SupabaseFrameRepository(
      client,
      ref.watch(dropdownOptionRepositoryProvider),
    );
  }
  return InMemoryFrameRepository(seed: mockFrames);
});

/// Shared frame state, loaded and mutated through the engine's
/// [FrameRepository] contract (async). Mutations validate through
/// the engine draft and surface ValidationException/NotFoundException.
class FramesNotifier extends AsyncNotifier<List<Frame>> {
  @override
  Future<List<Frame>> build() => ref.watch(frameRepositoryProvider).list();

  List<Frame> get _current => state.dataOrEmpty;

  Future<void> add(FrameDraft draft) async {
    final created = await ref.read(frameRepositoryProvider).create(draft);
    state = AsyncData([..._current, created]);
  }

  Future<void> replace(String id, FrameDraft draft) async {
    final updated = await ref.read(frameRepositoryProvider).update(id, draft);
    state = AsyncData([
      for (final f in _current)
        if (f.id == id) updated else f,
    ]);
  }

  Future<void> remove(String id) async {
    await ref.read(frameRepositoryProvider).delete(id);
    state = AsyncData(_current.where((f) => f.id != id).toList());
  }
}

final framesProvider = AsyncNotifierProvider<FramesNotifier, List<Frame>>(
  FramesNotifier.new,
);

/// Looks up a single frame by id; null while loading or when missing.
final frameByIdProvider = Provider.family<Frame?, String>((ref, id) {
  final frames = ref.watch(framesProvider).dataOrEmpty;
  for (final f in frames) {
    if (f.id == id) return f;
  }
  return null;
});
