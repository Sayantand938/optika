import 'package:engine/engine.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../mappers.dart';
import 'helpers.dart';

/// HTTP handlers for /api/v1/consultants.
class ConsultantHandlers {
  final ConsultantRepository _repo;

  ConsultantHandlers(this._repo);

  Future<Response> list(Request request) async {
    try {
      final search = request.url.queryParameters['search'];
      final consultants = await _repo.list(search: search);
      return dataResponse(consultants.map(consultantToApi).toList());
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> getById(Request request) async {
    try {
      final id = request.params['id']!;
      final consultant = await _repo.getById(id);
      if (consultant == null) {
        return errorResponse(404, 'NOT_FOUND', 'Consultant not found: $id');
      }
      return dataResponse(consultantToApi(consultant));
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> create(Request request) async {
    try {
      final body = await readJsonBody(request);
      final created = await _repo.create(consultantDraftFromApi(body));
      return dataResponse(consultantToApi(created), status: 201);
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> update(Request request) async {
    try {
      final id = request.params['id']!;
      final body = await readJsonBody(request);
      final updated = await _repo.update(id, consultantDraftFromApi(body));
      return dataResponse(consultantToApi(updated));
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
