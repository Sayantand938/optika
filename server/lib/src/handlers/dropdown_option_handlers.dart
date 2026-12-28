import 'package:engine/engine.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../mappers.dart' show requiredString;
import 'helpers.dart';

/// HTTP handlers for /api/v1/dropdown-options — managing the 14
/// dropdown option lists from Settings (docs/features/
/// dropdown_management.md).
class DropdownOptionHandlers {
  final DropdownOptionRepository _repo;

  DropdownOptionHandlers(this._repo);

  /// GET /api/v1/dropdown-options — every dropdown key with its
  /// display name and effective labels.
  Future<Response> list(Request request) async {
    try {
      final labels = await _repo.listLabels();
      return dataResponse([
        for (final key in DropdownCatalog.keys)
          {
            'key': key,
            'displayName': DropdownCatalog.displayName(key),
            'labels': labels[key] ?? const [],
          },
      ]);
    } catch (e) {
      return errorToResponse(e);
    }
  }

  /// POST /api/v1/dropdown-options — body {key, label} appends an
  /// option to a dropdown.
  Future<Response> add(Request request) async {
    try {
      final body = await readJsonBody(request);
      final key = requiredString(body, 'key');
      final label = requiredString(body, 'label');
      await _repo.addOption(key, label);
      return dataResponse({'key': key, 'label': label}, status: 201);
    } catch (e) {
      return errorToResponse(e);
    }
  }

  /// PATCH /api/v1/dropdown-options/&lt;key&gt; — body {oldLabel,
  /// newLabel} renames an option and cascades the new label to every
  /// record using the old one. Returns the updated record count.
  Future<Response> rename(Request request) async {
    try {
      final key = request.params['key']!;
      final body = await readJsonBody(request);
      final oldLabel = requiredString(body, 'oldLabel');
      final newLabel = requiredString(body, 'newLabel');
      final updated = await _repo.renameOption(key, oldLabel, newLabel);
      return dataResponse({
        'key': key,
        'oldLabel': oldLabel,
        'newLabel': newLabel,
        'updated': updated,
      });
    } catch (e) {
      return errorToResponse(e);
    }
  }

  /// GET /api/v1/dropdown-options/&lt;key&gt;/usage?label=... —
  /// per-column reference counts for one option.
  Future<Response> usage(Request request) async {
    try {
      final key = request.params['key']!;
      final label = _requireLabelParam(request);
      return dataResponse(await _repo.optionUsage(key, label));
    } catch (e) {
      return errorToResponse(e);
    }
  }

  /// DELETE /api/v1/dropdown-options/&lt;key&gt;?label=... — removes
  /// an option; 409 CONFLICT while existing records still use it.
  Future<Response> delete(Request request) async {
    try {
      final key = request.params['key']!;
      final label = _requireLabelParam(request);
      await _repo.deleteOption(key, label);
      return dataResponse({'deleted': label});
    } catch (e) {
      return errorToResponse(e);
    }
  }

  String _requireLabelParam(Request request) {
    final label = request.url.queryParameters['label'];
    if (label == null || label.trim().isEmpty) {
      throw ValidationException('label query parameter is required');
    }
    return label;
  }
}
