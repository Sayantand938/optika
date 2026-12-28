import 'package:engine/engine.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../product_mappers.dart';
import 'helpers.dart';

/// HTTP handlers for /api/v1/lenses.
class LensHandlers {
  final LensRepository _repo;

  LensHandlers(this._repo);

  Future<Response> list(Request request) async {
    try {
      final search = request.url.queryParameters['search'];
      final lenses = await _repo.list(search: search);
      return dataResponse(lenses.map(lensToApi).toList());
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> getById(Request request) async {
    try {
      final id = request.params['id']!;
      final lens = await _repo.getById(id);
      if (lens == null) {
        return errorResponse(404, 'NOT_FOUND', 'Lens not found: $id');
      }
      return dataResponse(lensToApi(lens));
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> create(Request request) async {
    try {
      final body = await readJsonBody(request);
      final created = await _repo.create(lensDraftFromApi(body));
      return dataResponse(lensToApi(created), status: 201);
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> update(Request request) async {
    try {
      final id = request.params['id']!;
      final body = await readJsonBody(request);
      final updated = await _repo.update(id, lensDraftFromApi(body));
      return dataResponse(lensToApi(updated));
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> delete(Request request) async {
    try {
      final id = request.params['id']!;
      await _repo.delete(id);
      return dataResponse({'deleted': id});
    } catch (e) {
      return errorToResponse(e);
    }
  }
}
