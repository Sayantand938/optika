import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/async_value_x.dart';
import '../providers/consultants_provider.dart';
import '../providers/customers_provider.dart';
import '../providers/draft_order_provider.dart';
import '../providers/frames_provider.dart';
import '../providers/lenses_provider.dart';
import '../providers/order_billing_provider.dart';
import '../providers/order_items_provider.dart';
import '../providers/order_wizard_provider.dart';
import '../theme/app_theme.dart';
import '../utils/order_format.dart';
import '../widgets/app_button.dart';
import '../widgets/order_confirmed_view.dart';
import '../widgets/order_priority_pill.dart';
import '../widgets/order_status_pill.dart';
import '../widgets/wizard_actions.dart';
import '../widgets/wizard_card.dart';

/// Wizard step 5 "Review & confirm" — port of
/// web/src/components/OrderStepSummary.tsx. Read-only draft summary
/// plus the Confirm button; once confirmed, shows a success state.
class OrderStepSummary extends ConsumerStatefulWidget {
  final VoidCallback onStartAnother;

  const OrderStepSummary({super.key, required this.onStartAnother});

  @override
  ConsumerState<OrderStepSummary> createState() => _OrderStepSummaryState();
}

class _OrderStepSummaryState extends ConsumerState<OrderStepSummary> {
  @override
  void initState() {
    super.initState();
    // Refresh draft + lines (no-ops without a draft; picks up edits).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(draftOrderProvider.notifier).load();
      ref.read(orderItemsProvider.notifier).loadItems();
    });
  }

  /// yyyy-MM-dd, formatted manually (no intl dependency).
  static String _formatDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  TextStyle get _labelStyle =>
      TextStyle(fontSize: 14, color: AppColors.neutral500);

  TextStyle get _sectionTitleStyle => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.neutral300,
  );

  TextStyle _valueStyle({bool bold = false, bool mono = false}) => TextStyle(
    fontSize: mono ? 12 : 14,
    fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
    color: AppColors.neutral200,
    fontFamily: mono ? 'monospace' : null,
  );

  String _productLabel(List<Frame> frames, List<Lens> lenses, String id) {
    for (final f in frames) {
      if (f.id == id) return '${f.brandName} ${f.modelCode}';
    }
    for (final l in lenses) {
      if (l.id == id) return '${l.brandName} ${l.modelCode}';
    }
    return 'Catalogue item';
  }

  String _consultationLabel(Order order, List<Consultant> consultants) {
    final id = order.consultantId;
    if (id == null) return 'Walk-in (no consultant)';
    Consultant? found;
    for (final c in consultants) {
      if (c.id == id) found = c;
    }
    final name = found == null
        ? id
        : '${found.salutation} ${found.firstName} ${found.lastName}';
    final date = order.consultationDate;
    return date == null ? name : '$name — ${_formatDate(date)}';
  }

  @override
  Widget build(BuildContext context) {
    final draftState = ref.watch(draftOrderProvider);
    final order = draftState.order;
    if (order == null) {
      // Spinner while the post-frame load is in flight — or about to
      // start — for an existing draft (avoids a one-frame flash of
      // the fallback). A load failure surfaces its own error instead
      // of the misleading no-draft message; the fallback itself shows
      // only when there is genuinely no draft.
      final hasDraft = ref.watch(
        orderWizardProvider.select((s) => s.draftId != null),
      );
      if (draftState.loading || (hasDraft && draftState.error == null)) {
        return const Center(child: CircularProgressIndicator());
      }
      return WizardCard(
        title: 'Summary',
        child: Text(
          draftState.error ??
              'No draft order — please complete the earlier steps.',
          style: _labelStyle,
        ),
      );
    }
    if (order.status == OrderStatus.confirmed) {
      return OrderConfirmedView(
        order: order,
        onStartAnother: widget.onStartAnother,
      );
    }
    return _reviewView(order, draftState);
  }

  /// Review view: the four summary sections plus the Confirm action.
  Widget _reviewView(Order order, DraftOrderState draftState) {
    final items = ref.watch(orderItemsProvider).items;
    final customers = ref.watch(customersProvider).dataOrEmpty;
    final consultants = ref.watch(consultantsProvider).dataOrEmpty;
    final frames = ref.watch(framesProvider).dataOrEmpty;
    final lenses = ref.watch(lensesProvider).dataOrEmpty;
    final confirming = draftState.confirming;

    Customer? customer;
    for (final c in customers) {
      if (c.id == order.customerId) customer = c;
    }
    final customerName = customer == null
        ? order.customerId
        : '${customer.firstName} ${customer.lastName}';
    final total = orderItemsTotal(items);
    final prescriptionText = order.prescription == null
        ? null
        : formatPrescription(order.prescription!);
    final paymentLabel = order.paymentMethod == null
        ? '—'
        : paymentMethodDisplayLabel(order.paymentMethod!);
    final balanceDue = formatINR(
      orderBalanceDue(total, order.discount, order.advance),
    );
    void confirm() => ref.read(draftOrderProvider.notifier).confirmOrder();

    final customerSection = _section('Customer & order', [
      _cell('Customer', customerName),
      _cell('Order ID', order.orderNumber),
      _cell('Order date', _formatDate(order.orderDate)),
      _cell('Priority', OrderPriorityPill(priority: order.priority)),
      if (order.notes != null) _cell('Notes', order.notes!, fullWidth: true),
    ]);
    final consultationSection = _section('Consultation & prescription', [
      _cell('Consultation', _consultationLabel(order, consultants)),
      _cell('Status', OrderStatusPill(status: order.status)),
      if (prescriptionText != null)
        _cell('Prescription', prescriptionText, fullWidth: true, mono: true),
    ]);
    final itemsSection = _section('Items (${items.length})', [
      if (items.isEmpty)
        _cell(null, 'No items on this order.', fullWidth: true)
      else
        for (final item in items)
          _cell(
            '${_productLabel(frames, lenses, item.productId)} × ${item.quantity}',
            formatINR(item.lineTotal),
          ),
      _cell('Total', formatINR(total), bold: true),
    ]);
    final billingSection = _section('Billing', [
      _cell('Discount', formatINR(order.discount)),
      _cell('Advance paid', formatINR(order.advance)),
      _cell('Payment method', paymentLabel),
      _cell('Balance due', balanceDue, bold: true),
    ]);

    return WizardCard(
      title: 'Review & confirm',
      description:
          'Check everything below — confirming makes the order permanent.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          customerSection,
          const SizedBox(height: 16),
          consultationSection,
          const SizedBox(height: 16),
          itemsSection,
          const SizedBox(height: 16),
          billingSection,
          WizardActions(
            error: draftState.error,
            hint:
                'Confirming makes this order permanent — it can no longer '
                'be edited or deleted.',
            children: [
              Opacity(
                opacity: confirming ? 0.5 : 1.0,
                child: AppButton(
                  label: confirming ? 'Confirming…' : 'Confirm order',
                  onTap: confirming ? () {} : confirm,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// One bordered summary section (React SummarySection): title + Wrap
  /// of half-width cells (the 2-column grid look).
  Widget _section(String title, List<Widget> cells) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.navy800),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(title, style: _sectionTitleStyle),
          ),
          Wrap(spacing: 16, runSpacing: 8, children: cells),
        ],
      ),
    );
  }

  /// Label/value cell (React SummaryRow): half section width, two per
  /// row ([fullWidth] spans both). [value] is a String or a Widget
  /// such as a pill; a null [label] renders no label.
  Widget _cell(
    String? label,
    Object value, {
    bool fullWidth = false,
    bool bold = false,
    bool mono = false,
  }) {
    final style = _valueStyle(bold: bold, mono: mono);
    final child = value is String ? Text(value, style: style) : value as Widget;
    return LayoutBuilder(
      builder: (context, c) => SizedBox(
        width: fullWidth ? c.maxWidth : (c.maxWidth - 16) / 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (label != null) Text(label, style: _labelStyle),
            child,
          ],
        ),
      ),
    );
  }
}
