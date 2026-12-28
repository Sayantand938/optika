/// Shared request helpers for the order handler tests.
///
/// The in-memory fakes live in fake_order_repository.dart and
/// fake_product_repositories.dart; kept separate so every file stays
/// under the 300-line limit (AGENTS.md Rule 3). Not executed as a test.
library;

import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:server/src/handlers/order_handlers.dart';

Future<Response> postOrder(
  OrderHandlers handlers,
  Map<String, dynamic> body,
) =>
    handlers.create(
      Request(
        'POST',
        Uri.parse('http://test/api/v1/orders'),
        body: jsonEncode(body),
      ),
    );

/// shelf_router injects path params via request context; emulate that
/// when calling handlers directly.
Request idRequest(String method, String id, {Object? body}) => Request(
      method,
      Uri.parse('http://test/api/v1/orders/$id'),
      context: {
        'shelf_router/params': {'id': id},
      },
      body: body,
    );

/// Request for the nested item routes (`/orders/<id>/items/<itemId>`).
Request itemRequest(
  String method,
  String id,
  String itemId, {
  Object? body,
}) =>
    Request(
      method,
      Uri.parse('http://test/api/v1/orders/$id/items/$itemId'),
      context: {
        'shelf_router/params': {'id': id, 'itemId': itemId},
      },
      body: body,
    );

Map<String, dynamic> createDraft({
  String? prefix,
  int? seq,
  String customerId = 'c1',
  String? priority,
}) {
  final body = <String, dynamic>{
    'customerId': customerId,
    'orderDate': '2026-12-28',
  };
  if (prefix != null) body['orderPrefix'] = prefix;
  if (seq != null) body['orderSeq'] = seq;
  if (priority != null) body['priority'] = priority;
  return body;
}

Map<String, dynamic> detailsBody({bool walkIn = true}) => {
      'walkIn': walkIn,
      if (!walkIn) 'consultantId': 'k1',
      if (!walkIn) 'consultationDate': '2026-12-20',
      'prescription': {
        'odSph': -2.25,
        'odCyl': -0.75,
        'odAxis': 90,
        'osSph': -2.0,
        'osCyl': -0.5,
        'osAxis': 85,
        'pd': 62,
      },
    };
