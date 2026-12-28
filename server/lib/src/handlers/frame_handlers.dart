import 'package:engine/engine.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../product_mappers.dart';
import 'helpers.dart';

/// HTTP handlers for /api/v1/frames.
class FrameHandlers {
  final FrameRepository _repo;

  FrameHandlers(this._repo);

  Future<Response> list(Request request) async {
    try {
      final search = request.url.queryParameters['search'];
      final frames = await _repo.list(search: search);
      return dataResponse(frames.map(frameToApi).toList());
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> getById(Request request) async {
    try {
      final id = request.params['id']!;
      final frame = await _repo.getById(id);
      if (frame == null) {
        return errorResponse(404, 'NOT_FOUND', 'Frame not found: $id');
      }
      return dataResponse(frameToApi(frame));
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> create(Request request) async {
    try {
      final body = await readJsonBody(request);
      final created = await _repo.create(frameDraftFromApi(body));
      return dataResponse(frameToApi(created), status: 201);
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> update(Request request) async {
    try {
      final id = request.params['id']!;
      final body = await readJsonBody(request);
      final updated = await _repo.update(id, frameDraftFromApi(body));
      return dataResponse(frameToApi(updated));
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
