import 'package:engine/engine.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../mappers.dart';
import 'helpers.dart';

/// HTTP handlers for /api/v1/customers.
class CustomerHandlers {
  final CustomerRepository _repo;

  CustomerHandlers(this._repo);

  Future<Response> list(Request request) async {
    try {
      final search = request.url.queryParameters['search'];
      final customers = await _repo.list(search: search);
      return dataResponse(customers.map(customerToApi).toList());
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> getById(Request request) async {
    try {
      final id = request.params['id']!;
      final customer = await _repo.getById(id);
      if (customer == null) {
        return errorResponse(404, 'NOT_FOUND', 'Customer not found: $id');
      }
      return dataResponse(customerToApi(customer));
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> create(Request request) async {
    try {
      final body = await readJsonBody(request);
      final created = await _repo.create(customerDraftFromApi(body));
      return dataResponse(customerToApi(created), status: 201);
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> update(Request request) async {
    try {
      final id = request.params['id']!;
      final body = await readJsonBody(request);
      final updated = await _repo.update(id, customerDraftFromApi(body));
      return dataResponse(customerToApi(updated));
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
