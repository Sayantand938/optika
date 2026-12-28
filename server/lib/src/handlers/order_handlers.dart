import 'package:engine/engine.dart';
import 'package:shelf/shelf.dart';

import '../order_detail_mappers.dart';
import '../order_mappers.dart';
import 'helpers.dart';

/// HTTP handlers for /api/v1/orders.
///
/// Every single-order endpoint returns the detail shape (order fields +
/// items + derived totals) so the client always replaces one consistent
/// object. Item prices are resolved here from the catalogue repositories
/// and snapshotted onto the line by the order repository.
class OrderHandlers {
  final OrderRepository _repo;
  final FrameRepository _frameRepo;
  final LensRepository _lensRepo;

  OrderHandlers(this._repo, this._frameRepo, this._lensRepo);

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
      return dataResponse(await _detail(order));
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> create(Request request) async {
    try {
      final body = await readJsonBody(request);
      final created = await _repo.create(orderDraftFromApi(body));
      return dataResponse(await _detail(created), status: 201);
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
      return dataResponse(await _detail(updated));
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

  /// Wizard step 3: add an item line. The unit price is snapshotted from
  /// the product's current offer price; unknown products are a 404.
  Future<Response> addItem(Request request) async {
    try {
      final id = requireIdParam(request);
      final body = await readJsonBody(request);
      final draft = orderItemDraftFromApi(body);
      final price = await _resolveOfferPrice(draft);
      await _repo.addItem(id, draft, price);
      final order = await _repo.getById(id);
      return dataResponse(await _detail(order!), status: 201);
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> setItemQuantity(Request request) async {
    try {
      final id = requireIdParam(request);
      final itemId = requireUuidParam(request, 'itemId');
      final body = await readJsonBody(request);
      final quantity = body['quantity'];
      if (quantity is! int) {
        throw ValidationException('quantity is required and must be an integer');
      }
      await _repo.setItemQuantity(id, itemId, quantity);
      final order = await _repo.getById(id);
      return dataResponse(await _detail(order!));
    } catch (e) {
      return errorToResponse(e);
    }
  }

  Future<Response> removeItem(Request request) async {
    try {
      final id = requireIdParam(request);
      final itemId = requireUuidParam(request, 'itemId');
      await _repo.removeItem(id, itemId);
      final order = await _repo.getById(id);
      return dataResponse(await _detail(order!));
    } catch (e) {
      return errorToResponse(e);
    }
  }

  /// Wizard step 4: billing (discount, advance, payment method).
  Future<Response> updateBilling(Request request) async {
    try {
      final id = requireIdParam(request);
      final body = await readJsonBody(request);
      final updated =
          await _repo.updateBilling(id, orderBillingDraftFromApi(body));
      return dataResponse(await _detail(updated));
    } catch (e) {
      return errorToResponse(e);
    }
  }

  /// Wizard step 5: confirm the draft (draft -> confirmed).
  Future<Response> confirm(Request request) async {
    try {
      final id = requireIdParam(request);
      final updated = await _repo.confirm(id);
      return dataResponse(await _detail(updated));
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

  /// The detail shape for an order: fields + item lines + derived totals.
  Future<Map<String, dynamic>> _detail(Order order) async =>
      orderDetailToApi(order, await _repo.listItems(order.id));

  /// Resolves the current offer price of the draft's product, throwing
  /// [NotFoundException] when the product does not exist.
  Future<double> _resolveOfferPrice(OrderItemDraft draft) async {
    switch (draft.productType) {
      case OrderItemType.frame:
        final frame = await _frameRepo.getById(draft.productId);
        if (frame == null) {
          throw NotFoundException('Frame not found: ${draft.productId}');
        }
        return frame.offerPrice;
      case OrderItemType.lens:
        final lens = await _lensRepo.getById(draft.productId);
        if (lens == null) {
          throw NotFoundException('Lens not found: ${draft.productId}');
        }
        return lens.offerPrice;
    }
  }
}
