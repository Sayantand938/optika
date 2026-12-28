/// Shared in-memory fake + request helpers for the order handler tests.
///
/// Kept out of the *_test.dart files so each test file stays under the
/// 300-line limit (AGENTS.md Rule 3). Not executed as a test itself.
library;

import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:shelf/shelf.dart';
import 'package:server/src/handlers/order_handlers.dart';

/// In-memory fake with v3 order-ID semantics:
/// per-prefix sequences (auto = max+1 or 1) + duplicate rejection.
class FakeOrderRepository implements OrderRepository {
  final List<Order> orders = [];

  @override
  Future<List<Order>> list() async =>
      List.of(orders.reversed); // newest first, like the real repo

  @override
  Future<Order?> getById(String id) async {
    for (final o in orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  /// Computed from the store (like the real repo's max query) so the
  /// counter correctly drops back after the max-seq order is deleted.
  @override
  Future<int> nextSeq(String prefix) async {
    final seqs = orders
        .where((o) => o.orderPrefix == prefix)
        .map((o) => o.orderSeq);
    if (seqs.isEmpty) return 1;
    return seqs.reduce((a, b) => a > b ? a : b) + 1;
  }

  @override
  Future<Order> create(OrderDraft draft) async {
    draft.validate();
    final seq = draft.orderSeq ?? await nextSeq(draft.orderPrefix);
    for (final o in orders) {
      if (o.orderPrefix == draft.orderPrefix && o.orderSeq == seq) {
        throw ValidationException(
          'Order ID ${draft.orderPrefix}-$seq already exists',
        );
      }
    }
    final order = Order(
      id: fakeId(orders.length + 1),
      customerId: draft.customerId,
      orderDate: draft.orderDate,
      status: OrderStatus.draft,
      notes: draft.notes,
      createdAt: DateTime.utc(2026, 12, 28, 10, orders.length),
      orderPrefix: draft.orderPrefix,
      orderSeq: seq,
    );
    orders.add(order);
    return order;
  }

  @override
  Future<Order> updateDetails(String id, OrderDetailsDraft draft) async {
    draft.validate();
    final index = orders.indexWhere((o) => o.id == id);
    if (index == -1) throw NotFoundException('Order not found: $id');
    final existing = orders[index];
    final updated = Order(
      id: existing.id,
      customerId: existing.customerId,
      orderDate: existing.orderDate,
      status: existing.status,
      notes: existing.notes,
      createdAt: existing.createdAt,
      consultantId: draft.effectiveConsultantId,
      consultationDate: draft.effectiveConsultationDate,
      prescription: Prescription.fromDraft(draft.prescription),
      orderPrefix: existing.orderPrefix,
      orderSeq: existing.orderSeq,
    );
    orders[index] = updated;
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    final index = orders.indexWhere((o) => o.id == id);
    if (index == -1) throw NotFoundException('Order not found: $id');
    ensureOrderDeletable(orders[index]);
    orders.removeAt(index);
  }
}

/// UUID-format id for the n-th order created through the fake (the
/// handler param guard requires well-formed UUIDs in tests too).
String fakeId(int n) =>
    '00000000-0000-0000-0000-${n.toString().padLeft(12, '0')}';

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

Map<String, dynamic> createDraft({
  String? prefix,
  int? seq,
  String customerId = 'c1',
}) {
  final body = <String, dynamic>{
    'customerId': customerId,
    'orderDate': '2026-12-28',
  };
  if (prefix != null) body['orderPrefix'] = prefix;
  if (seq != null) body['orderSeq'] = seq;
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
