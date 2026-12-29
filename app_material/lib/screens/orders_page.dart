import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/async_value_x.dart';
import '../providers/customers_provider.dart';
import '../providers/order_billing_provider.dart';
import '../providers/order_consultation_provider.dart';
import '../providers/wizard_items_provider.dart';
import '../providers/order_wizard_provider.dart';
import '../providers/orders_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/rounded_avatar.dart';
import '../widgets/status_pill.dart';
import 'order_preview_page.dart';
import 'order_wizard_page.dart';

/// Orders list — search bar + count line + cards, FAB opens the
/// new-order wizard at step 1. Search matches the order number and
/// customer name, client-side. Cards follow the owner-requested
/// reference design: an ORDER-number header row with a dotted
/// StatusPill, a divider, then the avatar row — customer name over
/// date · item count (loaded per order via orderItemsProvider) —
/// and a chevron. Item tap opens the order preview.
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
          ref.read(orderBillingProvider.notifier).reset();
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
                      itemBuilder: (context, i) => _OrderCard(
                        order: filtered[i],
                        customer: byId[filtered[i].customerId],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

}

/// One order card (owner-requested reference design). A private
/// helper widget — ConsumerWidget so it can watch its own item count
/// via orderItemsProvider without the list page rebuilding.
class _OrderCard extends ConsumerWidget {
  const _OrderCard({required this.order, required this.customer});

  final Order order;
  final Customer? customer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final name = customer == null
        ? '—'
        : formatPersonName(
            customer!.salutation,
            customer!.firstName,
            customer!.lastName,
          );
    final initials = customer == null
        ? '?'
        : '${customer!.firstName.isNotEmpty ? customer!.firstName[0] : ''}'
            '${customer!.lastName.isNotEmpty ? customer!.lastName[0] : ''}';
    final itemCount =
        ref.watch(orderItemsProvider(order.id)).dataOrEmpty.length;
    final muted = text.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => OrderPreviewPage(orderId: order.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'ORDER ${order.orderNumber}',
                      style: text.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  StatusPill(
                    label: formatCapitalized(order.status.label),
                    showDot: true,
                  ),
                ],
              ),
              const Divider(height: 20),
              Row(
                children: [
                  RoundedAvatar(text: initials, size: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 14,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(formatDate(order.orderDate), style: muted),
                            const SizedBox(width: 8),
                            Text('·', style: muted),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 14,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$itemCount '
                              '${itemCount == 1 ? 'item' : 'items'}',
                              style: muted,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
