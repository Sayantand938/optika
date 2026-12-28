import 'package:engine/engine.dart';
import 'package:supabase/supabase.dart';

import 'postgrest_errors.dart';

/// Supabase-backed [DropdownOptionRepository] for the Flutter app.
///
/// The app talks to Supabase directly with the publishable key — it
/// never calls the server HTTP API (project AGENTS.md). Reads the
/// managed lists from public.dropdown_options and falls back to
/// [DropdownCatalog.defaultLabels] while the migration is not applied
/// (table missing), so the app keeps working with today's hardcoded
/// lists. Once the table exists its contents are authoritative.
/// Renames cascade through the rename_dropdown_option RPC; usage
/// counts come from dropdown_option_usage.
class SupabaseDropdownOptionRepository implements DropdownOptionRepository {
  static const _table = 'dropdown_options';

  final SupabaseClient _client;

  /// Cache of the effective lists; invalidated on every mutation.
  Map<String, List<String>>? _cache;

  SupabaseDropdownOptionRepository(this._client);

  @override
  Future<Map<String, List<String>>> listLabels() async {
    final cached = _cache;
    if (cached != null) return cached;
    final labels = await _fetchLabels();
    _cache = labels;
    return labels;
  }

  Future<Map<String, List<String>>> _fetchLabels() async {
    final List<Map<String, dynamic>> rows;
    try {
      rows = await _client
          .from(_table)
          .select('dropdown_key, label, sort_order')
          .order('sort_order');
    } on PostgrestException catch (e) {
      if (_isMissingRelation(e)) return _defaults();
      rethrowAsValidation(e);
    }
    final labels = <String, List<String>>{
      for (final key in DropdownCatalog.keys) key: [],
    };
    for (final row in rows) {
      labels
          .putIfAbsent(row['dropdown_key'] as String, () => [])
          .add(row['label'] as String);
    }
    return labels;
  }

  Map<String, List<String>> _defaults() => {
    for (final key in DropdownCatalog.keys)
      key: DropdownCatalog.defaultsFor(key),
  };

  @override
  Future<void> addOption(String key, String label) async {
    _requireKey(key);
    DropdownCatalog.requireValidLabel(label);
    final labels = await listLabels();
    if ((labels[key] ?? const []).contains(label)) {
      throw ValidationException(
        'Option "$label" already exists for '
        '${DropdownCatalog.displayName(key)}',
      );
    }
    try {
      final existing = await _client
          .from(_table)
          .select('sort_order')
          .eq('dropdown_key', key);
      var maxOrder = -1;
      for (final row in existing) {
        final order = row['sort_order'] as int;
        if (order > maxOrder) maxOrder = order;
      }
      await _client.from(_table).insert({
        'dropdown_key': key,
        'label': label,
        'sort_order': maxOrder + 1,
      });
    } on PostgrestException catch (e) {
      if (_isMissingRelation(e)) throw _notEnabled();
      rethrowAsValidation(e);
    }
    _cache = null;
  }

  @override
  Future<int> renameOption(
    String key,
    String oldLabel,
    String newLabel,
  ) async {
    _requireKey(key);
    DropdownCatalog.requireValidLabel(newLabel);
    try {
      final result = await _client.rpc('rename_dropdown_option', params: {
        'p_key': key,
        'p_old': oldLabel,
        'p_new': newLabel,
      });
      _cache = null;
      return (result as num).toInt();
    } on PostgrestException catch (e) {
      if (_isMissingRelation(e)) throw _notEnabled();
      final message = postgrestMessage(e);
      if (message.contains('not found')) {
        throw NotFoundException(
          'Option "$oldLabel" not found in '
          '${DropdownCatalog.displayName(key)}',
        );
      }
      if (message.contains('already exists')) {
        throw ValidationException(
          'Option "$newLabel" already exists for '
          '${DropdownCatalog.displayName(key)}',
        );
      }
      rethrowAsValidation(e);
    }
  }

  @override
  Future<Map<String, int>> optionUsage(String key, String label) async {
    _requireKey(key);
    try {
      final result = await _client.rpc('dropdown_option_usage', params: {
        'p_key': key,
        'p_label': label,
      });
      final map = result as Map<String, dynamic>;
      return {
        for (final entry in map.entries)
          entry.key: (entry.value as num).toInt(),
      };
    } on PostgrestException catch (e) {
      if (_isMissingRelation(e)) throw _notEnabled();
      rethrowAsValidation(e);
    }
  }

  @override
  Future<void> deleteOption(String key, String label) async {
    _requireKey(key);
    final usage = await optionUsage(key, label);
    final total = usage.values.fold(0, (sum, count) => sum + count);
    if (total > 0) {
      final detail = usage.entries
          .map((e) => '${e.key}: ${e.value}')
          .join(', ');
      throw ConflictException(
        'Cannot delete "$label" — still used by $total '
        'record${total == 1 ? '' : 's'} ($detail)',
      );
    }
    final labels = await listLabels();
    if (!(labels[key] ?? const []).contains(label)) {
      throw NotFoundException(
        'Option "$label" not found in ${DropdownCatalog.displayName(key)}',
      );
    }
    try {
      await _client
          .from(_table)
          .delete()
          .eq('dropdown_key', key)
          .eq('label', label);
    } on PostgrestException catch (e) {
      if (_isMissingRelation(e)) throw _notEnabled();
      rethrowAsValidation(e);
    }
    _cache = null;
  }

  void _requireKey(String key) {
    if (!DropdownCatalog.isValidKey(key)) {
      throw ValidationException('Unknown dropdown key: $key');
    }
  }

  /// Missing table (migration not applied) or missing RPC function.
  bool _isMissingRelation(PostgrestException e) {
    final code = postgrestCode(e) ?? '';
    return code == '42P01' ||
        code == 'PGRST202' ||
        code == 'PGRST205' ||
        code == '404';
  }

  ValidationException _notEnabled() => const ValidationException(
    'Dropdown option management is not set up yet',
  );
}
