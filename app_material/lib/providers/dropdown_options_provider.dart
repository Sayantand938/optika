import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/in_memory_dropdown_option_repository.dart';
import '../repositories/supabase_dropdown_option_repository.dart';
import 'supabase_client_provider.dart';

/// The app-side persistence implementation behind the engine's
/// [DropdownOptionRepository] contract (docs/features/
/// dropdown_management.md). Direct Supabase when configured, in-memory
/// seeded with the catalog defaults otherwise.
final dropdownOptionRepositoryProvider = Provider<DropdownOptionRepository>((
  ref,
) {
  final client = ref.watch(supabaseClientProvider);
  if (client != null) return SupabaseDropdownOptionRepository(client);
  return InMemoryDropdownOptionRepository();
});

/// The effective option labels for every dropdown key, loaded through
/// the repository (which falls back to the catalog defaults while the
/// managed lists are unavailable).
class DropdownOptionsNotifier
    extends AsyncNotifier<Map<String, List<String>>> {
  @override
  Future<Map<String, List<String>>> build() =>
      ref.watch(dropdownOptionRepositoryProvider).listLabels();

  DropdownOptionRepository get _repo =>
      ref.read(dropdownOptionRepositoryProvider);

  Future<void> _reload() async {
    state = AsyncData(await _repo.listLabels());
  }

  Future<void> addOption(String key, String label) async {
    await _repo.addOption(key, label);
    await _reload();
  }

  /// Renames and cascades; returns the updated record count.
  Future<int> renameOption(
    String key,
    String oldLabel,
    String newLabel,
  ) async {
    final updated = await _repo.renameOption(key, oldLabel, newLabel);
    await _reload();
    return updated;
  }

  Future<void> deleteOption(String key, String label) async {
    await _repo.deleteOption(key, label);
    await _reload();
  }

  Future<Map<String, int>> fetchUsage(String key, String label) =>
      _repo.optionUsage(key, label);
}

final dropdownOptionsProvider =
    AsyncNotifierProvider<DropdownOptionsNotifier, Map<String, List<String>>>(
      DropdownOptionsNotifier.new,
    );

/// The effective labels for one dropdown key — the managed list once
/// loaded, the catalog defaults while loading or on error (so forms
/// keep working pre-migration).
final dropdownLabelsProvider = Provider.family<List<String>, String>((
  ref,
  key,
) {
  final labels = ref.watch(dropdownOptionsProvider);
  final managed = labels.asData?.value[key];
  return managed ?? DropdownCatalog.defaultsFor(key);
});
