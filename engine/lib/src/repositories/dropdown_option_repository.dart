import '../models/dropdown.dart';

/// Persistence contract for the managed dropdown option lists
/// (docs/features/dropdown_management.md).
///
/// The engine defines the interface; implementations live outside the
/// engine — Supabase-backed in the server (web lane) and in the Flutter
/// app (direct lane), in-memory for tests and design-time runs.
abstract interface class DropdownOptionRepository {
  /// The effective option labels for every dropdown key.
  ///
  /// Implementations fall back to [DropdownCatalog.defaultLabels] when
  /// the managed lists are unavailable (migration not applied, table
  /// unreachable or empty) so both apps keep working with today's
  /// hardcoded lists.
  Future<Map<String, List<String>>> listLabels();

  /// Appends [label] to the options of [key].
  ///
  /// Throws [ValidationException] for an unknown key, an invalid label,
  /// or a duplicate label.
  Future<void> addOption(String key, String label);

  /// Renames [oldLabel] to [newLabel] in [key] and cascades the new
  /// label to every record that uses the old one (atomically, in the
  /// persistence layer). Returns the number of cascaded record updates.
  ///
  /// Throws [NotFoundException] if the option does not exist and
  /// [ValidationException] if the new label is invalid or already used.
  Future<int> renameOption(String key, String oldLabel, String newLabel);

  /// Per-column reference counts for one option, e.g.
  /// `{"customers.gender": 3}`. Only nonzero counts are included.
  Future<Map<String, int>> optionUsage(String key, String label);

  /// Removes [label] from the options of [key].
  ///
  /// Throws [ConflictException] when existing records still use the
  /// label (the message carries the usage counts) and
  /// [NotFoundException] if the option does not exist.
  Future<void> deleteOption(String key, String label);
}
