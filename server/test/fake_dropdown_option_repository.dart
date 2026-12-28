/// In-memory [DropdownOptionRepository] fake for the handler tests.
///
/// Seeded with the catalog defaults and mimics the Supabase
/// implementation's error behavior (unknown key -> ValidationException,
/// missing option -> NotFoundException, in-use delete ->
/// ConflictException). Kept in its own file so test files stay under
/// the 300-line limit (AGENTS.md Rule 3). Not executed as a test.
library;

import 'package:engine/engine.dart';

class FakeDropdownOptionRepository implements DropdownOptionRepository {
  final Map<String, List<String>> labels = {
    for (final key in DropdownCatalog.keys)
      key: List.of(DropdownCatalog.defaultsFor(key)),
  };

  /// Simulated per-column usage counts, keyed by '$key/$label'.
  final Map<String, Map<String, int>> usage = {};

  @override
  Future<Map<String, List<String>>> listLabels() async =>
      {for (final e in labels.entries) e.key: List.of(e.value)};

  @override
  Future<void> addOption(String key, String label) async {
    _requireKey(key);
    DropdownCatalog.requireValidLabel(label);
    if (labels[key]!.contains(label)) {
      throw ValidationException('Option "$label" already exists');
    }
    labels[key]!.add(label);
  }

  @override
  Future<int> renameOption(String key, String oldLabel, String newLabel) async {
    _requireKey(key);
    DropdownCatalog.requireValidLabel(newLabel);
    if (!labels[key]!.contains(oldLabel)) {
      throw NotFoundException('Option "$oldLabel" not found');
    }
    if (labels[key]!.contains(newLabel)) {
      throw ValidationException('Option "$newLabel" already exists');
    }
    labels[key]![labels[key]!.indexOf(oldLabel)] = newLabel;
    final entry = usage.remove('$key/$oldLabel');
    final count = entry?.values.fold(0, (a, b) => a + b) ?? 0;
    if (entry != null) usage['$key/$newLabel'] = entry;
    return count;
  }

  @override
  Future<Map<String, int>> optionUsage(String key, String label) async {
    _requireKey(key);
    return Map.of(usage['$key/$label'] ?? const {});
  }

  @override
  Future<void> deleteOption(String key, String label) async {
    _requireKey(key);
    final counts = usage['$key/$label'] ?? const <String, int>{};
    final total = counts.values.fold(0, (a, b) => a + b);
    if (total > 0) {
      throw ConflictException(
        'Cannot delete "$label" — still used by $total records',
      );
    }
    if (!labels[key]!.remove(label)) {
      throw NotFoundException('Option "$label" not found');
    }
  }

  void _requireKey(String key) {
    if (!DropdownCatalog.isValidKey(key)) {
      throw ValidationException('Unknown dropdown key: $key');
    }
  }
}
