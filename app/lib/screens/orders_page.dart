import 'dart:developer';

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/async_value_x.dart';
import '../providers/customers_provider.dart';
import '../providers/orders_provider.dart';
import '../repositories/order_mappers.dart';
import '../theme/app_theme.dart';
import '../utils/order_pdf_export.dart';
import '../utils/responsive.dart';
import '../widgets/add_button.dart';
import '../widgets/app_search_bar.dart';
import '../widgets/async_gate.dart';
import 'order_table.dart';

/// Orders list page — port of web/src/components/OrdersPage.tsx.
/// Title + 'X of Y orders' count, search + New order row, ephemeral
/// delete error line above the table. Search covers order number,
/// customer name, status label, and order date (case-insensitive).
/// Only draft rows offer delete (enforced by the engine); a successful
/// delete reloads through [OrdersNotifier.refresh].
class OrdersPage extends ConsumerStatefulWidget {
  final VoidCallback onNewOrder;

  const OrdersPage({super.key, required this.onNewOrder});

  @override
  ConsumerState<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends ConsumerState<OrdersPage> {
  final _search = TextEditingController();
  String _query = '';
  String? _error;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _customerName(
    List<Customer> customers,
    String id, {
    String fallback = '—',
  }) {
    for (final c in customers) {
      if (c.id == id) return '${c.firstName} ${c.lastName}';
    }
    return fallback;
  }

  List<Order> _filtered(List<Order> orders, List<Customer> customers) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return orders;
    return orders.where((o) {
      return o.orderNumber.toLowerCase().contains(q) ||
          _customerName(
            customers,
            o.customerId,
            fallback: '',
          ).toLowerCase().contains(q) ||
          o.status.label.contains(q) ||
          dateOnly(o.orderDate).contains(q);
    }).toList();
  }

  /// Engine exceptions carry a clean `message` field (Rule 6); anything
  /// else gets a generic label.
  String _cleanMessage(Object e) => switch (e) {
    ValidationException() => e.message,
    NotFoundException() => e.message,
    ConflictException() => e.message,
    _ => 'Failed to delete order',
  };

  Future<void> _handleDelete(String id) async {
    try {
      await ref.read(orderRepositoryProvider).delete(id);
      await ref.read(ordersProvider.notifier).refresh();
      setState(() => _error = null);
    } catch (e, st) {
      // Rule 6: log the full error internally; the UI only ever sees the
      // clean message.
      log('Order delete failed', error: e, stackTrace: st);
      setState(() => _error = _cleanMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(ordersProvider);
    final customers = ref.watch(customersProvider).dataOrEmpty;
    return AsyncGate<List<Order>>(
      value: ordersAsync,
      errorLabel: 'Failed to load orders',
      builder: (orders) => _buildContent(orders, customers),
    );
  }

  Widget _buildContent(List<Order> orders, List<Customer> customers) {
    final filtered = _filtered(orders, customers);
    return Container(
      color: AppColors.navy950,
      padding: context.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Orders', style: AppText.h2),
          const SizedBox(height: 4),
          Text(
            '${filtered.length} of ${orders.length} orders',
            style: AppText.bodySmall,
          ),
          const SizedBox(height: 24),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: AppSearchBar(
                    controller: _search,
                    hintText: 'Search by order no, customer, status...',
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                const SizedBox(width: 12),
                AspectRatio(
                  aspectRatio: 1,
                  child: AddButton(
                    onTap: widget.onNewOrder,
                    tooltip: 'New order',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_error != null) ...[
            Text(
              _error!,
              style: TextStyle(
                fontSize: AppFontSizes.label,
                color: AppColors.red400,
              ),
            ),
            const SizedBox(height: 16),
          ],
          Expanded(
            child: OrderTable(
              orders: filtered,
              customerName: (id) => _customerName(customers, id),
              onDelete: _handleDelete,
              onExportPdf: (id) => exportOrderPdf(ref, context, id),
            ),
          ),
        ],
      ),
    );
  }
}
