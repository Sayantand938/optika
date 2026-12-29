import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/dropdown_options_provider.dart';
import '../providers/order_billing_provider.dart';
import '../providers/order_wizard_provider.dart';
import '../providers/wizard_items_provider.dart';
import '../utils/format.dart';
import '../widgets/wizard_nav_bar.dart';

/// Wizard step 4 'Billing' — the items total (read-only, computed
/// from the order lines), the editable discount and advance amounts,
/// the payment method, and the live balance due. Next applies the
/// billing through the engine's repository contract (which validates
/// the amounts against the items total) and advances to step 5.
class OrderStepBillingPage extends ConsumerStatefulWidget {
  const OrderStepBillingPage({super.key});

  @override
  ConsumerState<OrderStepBillingPage> createState() =>
      _OrderStepBillingPageState();
}

class _OrderStepBillingPageState
    extends ConsumerState<OrderStepBillingPage> {
  @override
  void initState() {
    super.initState();
    // Fresh lines for the totals (same pattern as step 3).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(wizardItemsProvider.notifier).loadItems();
    });
  }

  /// Live-display parse: blank or junk reads as 0 (the engine
  /// validates the real values at submit).
  static double _parseOrZero(String raw) {
    final v = double.tryParse(raw.trim());
    return (v == null || !v.isFinite) ? 0.0 : v;
  }

  Future<void> _next() async {
    await ref.read(orderBillingProvider.notifier).submitStepFour();
    if (!mounted) return;
    // Engine/validation errors surface as a SnackBar, like step 1.
    final error = ref.read(orderBillingProvider).error;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final billing = ref.watch(orderBillingProvider);
    final notifier = ref.read(orderBillingProvider.notifier);
    final items = ref.watch(wizardItemsProvider).items;
    final methods = ref.watch(dropdownLabelsProvider('payment_method'));

    final itemsTotal = orderItemsTotal(items);
    final discount = _parseOrZero(billing.discount);
    final advance = _parseOrZero(billing.advance);
    final balance = orderBalanceDue(itemsTotal, discount, advance);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _amountRow(context, 'Items Total', itemsTotal),
                _amountRow(context, 'Discount', -discount),
                _amountRow(context, 'Advance', -advance),
                const Divider(height: 24),
                _amountRow(
                  context,
                  'Balance Due',
                  balance,
                  bold: true,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _field(TextFormField(
          initialValue: billing.discount,
          decoration: const InputDecoration(
            labelText: 'Discount (optional)',
            prefixText: '₹ ',
          ),
          keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
          onChanged: notifier.setDiscount,
        )),
        _field(TextFormField(
          initialValue: billing.advance,
          decoration: const InputDecoration(
            labelText: 'Advance Payment (optional)',
            prefixText: '₹ ',
          ),
          keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
          onChanged: notifier.setAdvance,
        )),
        _field(DropdownButtonFormField<String>(
          initialValue: billing.paymentMethod,
          decoration: const InputDecoration(labelText: 'Payment Method'),
          items: [
            for (final m in _methodOptions(methods, billing))
              DropdownMenuItem(value: m, child: Text(m)),
          ],
          onChanged: (v) => notifier.setPaymentMethod(v!),
        )),
        const SizedBox(height: 24),
        WizardNavBar(
          onBack: () =>
              ref.read(orderWizardProvider.notifier).previousStep(),
          onNext: _next,
          submitting: billing.submitting,
        ),
      ],
    );
  }

  /// One computed-amount row: label left, INR value right.
  Widget _amountRow(
    BuildContext context,
    String label,
    double value, {
    bool bold = false,
  }) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final style = bold ? text.titleMedium : text.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: style?.copyWith(
              color: bold ? null : scheme.onSurfaceVariant,
            ),
          ),
          Text(
            value < 0
                ? '- ${formatInr(-value)}'
                : formatInr(value),
            style: style,
          ),
        ],
      ),
    );
  }

  Widget _field(Widget child) =>
      Padding(padding: const EdgeInsets.only(bottom: 12), child: child);

  /// Payment-method options — the managed dropdown labels, guaranteed
  /// to contain the current selection (same pattern as step 1's
  /// priority dropdown).
  List<String> _methodOptions(
    List<String> methods,
    OrderBillingState billing,
  ) {
    if (methods.isEmpty) return [billing.paymentMethod];
    if (methods.contains(billing.paymentMethod)) return methods;
    return [billing.paymentMethod, ...methods];
  }
}
