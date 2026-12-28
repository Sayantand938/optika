import 'package:engine/engine.dart';

/// In-memory [DropdownOptionRepository] — the config-free fallback
/// (tests, design-time runs) when no Supabase config was provided at
/// build time. Seeded with the catalog defaults; mutations apply to
/// the in-memory lists. Usage counts are always empty (the in-memory
/// entity repositories are not cross-queried), so deletes are never
/// blocked here.
class InMemoryDropdownOptionRepository implements DropdownOptionRepository {
  final Map<String, List<String>> _labels = {
    for (final key in DropdownCatalog.keys)
      key: List.of(DropdownCatalog.defaultsFor(key)),
  };

  @override
  Future<Map<String, List<String>>> listLabels() async => {
    for (final entry in _labels.entries)
      entry.key: List.unmodifiable(entry.value),
  };

  @override
  Future<void> addOption(String key, String label) async {
    _requireKey(key);
    DropdownCatalog.requireValidLabel(label);
    if (_labels[key]!.contains(label)) {
      throw ValidationException('Option "$label" already exists');
    }
    _labels[key]!.add(label);
  }

  @override
  Future<int> renameOption(
    String key,
    String oldLabel,
    String newLabel,
  ) async {
    _requireKey(key);
    DropdownCatalog.requireValidLabel(newLabel);
    final labels = _labels[key]!;
    if (!labels.contains(oldLabel)) {
      throw NotFoundException('Option "$oldLabel" not found');
    }
    if (labels.contains(newLabel)) {
      throw ValidationException('Option "$newLabel" already exists');
    }
    labels[labels.indexOf(oldLabel)] = newLabel;
    return 0; // no records are cascaded in the in-memory lane
  }

  @override
  Future<Map<String, int>> optionUsage(String key, String label) async {
    _requireKey(key);
    return {};
  }

  @override
  Future<void> deleteOption(String key, String label) async {
    _requireKey(key);
    if (!_labels[key]!.remove(label)) {
      throw NotFoundException('Option "$label" not found');
    }
  }

  void _requireKey(String key) {
    if (!DropdownCatalog.isValidKey(key)) {
      throw ValidationException('Unknown dropdown key: $key');
    }
  }
}
