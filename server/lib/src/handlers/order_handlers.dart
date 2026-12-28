import 'package:engine/engine.dart';
import 'package:shelf/shelf.dart';

import '../order_mappers.dart';
import 'helpers.dart';

/// HTTP handlers for /api/v1/orders.
class OrderHandlers {
  final OrderRepository _repo;

  OrderHandlers(this._repo);

  Future<Response> list(Request request) async {
    try {
      final orders = await _repo.list();
      return dataResponse(orders.map(orderToApi).toList());
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> getById(Request request) async {
    try {
      final id = requireIdParam(request);
      final order = await _repo.getById(id);
      if (order == null) {
        return errorResponse(404, 'NOT_FOUND', 'Order not found: $id');
      }
      return dataResponse(orderToApi(order));
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> create(Request request) async {
    try {
      final body = await readJsonBody(request);
      final created = await _repo.create(orderDraftFromApi(body));
      return dataResponse(orderToApi(created), status: 201);
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> updateDetails(Request request) async {
    try {
      final id = requireIdParam(request);
      final body = await readJsonBody(request);
      final updated =
          await _repo.updateDetails(id, orderDetailsDraftFromApi(body));
      return dataResponse(orderToApi(updated));
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> nextSeq(Request request) async {
    try {
      final prefix = request.url.queryParameters['prefix'] ?? 'ABC';
      final seq = await _repo.nextSeq(prefix);
      return dataResponse({'prefix': prefix, 'nextSeq': seq});
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> delete(Request request) async {
    try {
      final id = requireIdParam(request);
      await _repo.delete(id);
      return dataResponse({'deleted': id});
    } catch (e) {
      return errorToResponse(e);
    }
  }
}
