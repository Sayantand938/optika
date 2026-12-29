import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/async_value_x.dart';
import '../providers/customers_provider.dart';
import '../providers/order_consultation_provider.dart';
import '../providers/wizard_items_provider.dart';
import '../providers/order_wizard_provider.dart';
import '../providers/orders_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/rounded_avatar.dart';
import 'order_preview_page.dart';
import 'order_wizard_page.dart';

/// Orders list — stock M3 widgets only (SearchBar, Card, ListTile).
/// Search matches the order number and customer name, client-side.
/// Cards open the order preview (kebab: Share PDF). The FAB opens the
/// new-order wizard at step 1 (later steps are placeholders for now).
class OrdersPage extends ConsumerStatefulWidget {
  const OrdersPage({super.key});

  @override
  ConsumerState<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends ConsumerState<OrdersPage> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider);
    final customers = ref.watch(customersProvider).dataOrEmpty;
    return Scaffold(
      body: orders.when(
        data: (list) => _buildContent(list, customers),
        error: (e, st) => _error('Failed to load orders'),
        loading: _loading,
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New order',
        onPressed: () {
          // Fresh wizard every time the FAB opens it.
          ref.read(orderWizardProvider.notifier).reset();
          ref.read(orderConsultationProvider.notifier).reset();
          ref.read(wizardItemsProvider.notifier).reset();
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const OrderWizardPage(),
            ),
          );
        },
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(fabCornerRadius),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _error(String label) => Center(
        child: Text(
          label,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      );

  Widget _loading() => const Center(child: CircularProgressIndicator());

  Widget _buildContent(List<Order> orders, List<Customer> customers) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final byId = {for (final c in customers) c.id: c};
    final q = _query.trim().toLowerCase();

    String customerName(String id) {
      final c = byId[id];
      return c == null
          ? '—'
          : '${c.salutation} ${c.firstName} ${c.lastName}';
    }

    final filtered = orders.where((o) {
      if (q.isEmpty) return true;
      return o.orderNumber.toLowerCase().contains(q) ||
          customerName(o.customerId).toLowerCase().contains(q);
    }).toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SearchBar(
                controller: _search,
                hintText: 'Search orders',
                leading: const Icon(Icons.search),
                shape: const WidgetStatePropertyAll<OutlinedBorder?>(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(surfaceCornerRadius),
                  ),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${filtered.length} of ${orders.length} orders',
                  style: text.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        'No orders found',
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) =>
                          _orderCard(filtered[i], byId),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _orderCard(Order order, Map<String, Customer> byId) {
    final customer = byId[order.customerId];
    final name = customer == null
        ? '—'
        : '${customer.salutation} ${customer.firstName} '
            '${customer.lastName}';
    final initials = customer == null
        ? '?'
        : '${customer.firstName.isNotEmpty ? customer.firstName[0] : ''}'
            '${customer.lastName.isNotEmpty ? customer.lastName[0] : ''}';
    return Card(
      child: ListTile(
        leading: RoundedAvatar(text: initials),
        title: Text(order.orderNumber),
        subtitle: Text('$name · ${formatDate(order.orderDate)}'),
        trailing: Chip(label: Text(_capitalized(order.status.label))),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => OrderPreviewPage(orderId: order.id),
          ),
        ),
      ),
    );
  }

  static String _capitalized(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}
