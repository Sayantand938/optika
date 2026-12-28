import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/draft_order_provider.dart';
import '../providers/dropdown_options_provider.dart';
import '../providers/order_billing_provider.dart';
import '../providers/order_items_provider.dart';
import '../providers/order_wizard_provider.dart';
import '../theme/app_theme.dart';
import '../utils/order_format.dart';
import '../widgets/app_button.dart';
import '../widgets/app_form_field.dart';
import '../widgets/order_total_panel.dart';
import '../widgets/wizard_actions.dart';
import '../widgets/wizard_card.dart';

/// Wizard step 4 "Billing" — port of
/// web/src/components/OrderStepBilling.tsx. The total is computed from
/// the item lines (engine [orderItemsTotal]); discount, advance and
/// payment method are edited here and the balance due is derived live
/// (engine [orderBalanceDue]). Submit validates through the repository
/// (engine [OrderBillingDraft.validate]). No Back button —
/// back-navigation is a recorded follow-up for a later leg.
class OrderStepBilling extends ConsumerStatefulWidget {
  const OrderStepBilling({super.key});

  @override
  ConsumerState<OrderStepBilling> createState() => _OrderStepBillingState();
}

class _OrderStepBillingState extends ConsumerState<OrderStepBilling> {
  late final TextEditingController _discountController;
  late final TextEditingController _advanceController;
  bool _syncing = false;

  /// Draft id the form was last prefilled for — the port of the React
  /// useEffect(prefillFromOrder, [orderId]).
  String? _prefilledFor;

  @override
  void initState() {
    super.initState();
    final s = ref.read(orderBillingProvider);
    final notifier = ref.read(orderBillingProvider.notifier);
    _discountController = _wired(s.discount, notifier.setDiscount);
    _advanceController = _wired(s.advance, notifier.setAdvance);
    // Fresh authoritative record + lines (no-ops without a draft;
    // they refresh after back-navigation edits). Post-frame, not
    // directly in initState: a notifier method invoked during the
    // build phase applies its synchronous state update but riverpod
    // 3.5.0 drops the post-await one (verified with a scratch test) —
    // the same pattern order_step_products.dart and the summary
    // screen use.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(draftOrderProvider.notifier).load();
      ref.read(orderItemsProvider.notifier).loadItems();
    });
  }

  /// Controller whose edits push to the notifier; [_syncing] guards
  /// against listener feedback during programmatic syncs.
  TextEditingController _wired(String text, void Function(String) push) {
    late final TextEditingController c;
    c = TextEditingController(text: text)
      ..addListener(() {
        if (!_syncing) push(c.text);
      });
    return c;
  }

  @override
  void dispose() {
    _discountController.dispose();
    _advanceController.dispose();
    super.dispose();
  }

  /// Prefills once per draft when the authoritative record arrives,
  /// but only while the form is still pristine — a load that resolves
  /// after the user started typing never clobbers their input.
  void _prefillIfPristine() {
    final order = ref.read(draftOrderProvider).order;
    final draftId = ref.read(orderWizardProvider).draftId;
    final billing = ref.read(orderBillingProvider);
    if (order == null || draftId == null || _prefilledFor == draftId) return;
    if (billing.discount.isNotEmpty ||
        billing.advance.isNotEmpty ||
        billing.paymentMethod.isNotEmpty) {
      return;
    }
    _prefilledFor = draftId;
    ref.read(orderBillingProvider.notifier).prefillFromOrder(order);
    final b = ref.read(orderBillingProvider);
    _syncing = true;
    _discountController.text = b.discount;
    _advanceController.text = b.advance;
    _syncing = false;
  }

  TextStyle get _inputStyle =>
      TextStyle(fontSize: 16, color: AppColors.neutral100);

  /// Label row with the React "(optional)" note or required star.
  Widget _label(String text, {bool optional = false, bool required = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text, style: AppText.label),
        if (optional)
          Text(
            ' (optional)',
            style: TextStyle(fontSize: 12, color: AppColors.neutral600),
          ),
        if (required) Text(' *', style: AppText.label),
      ],
    );
  }

  /// Live-preview parse: blank or unparseable input counts as 0 for
  /// the balance preview, like the React `Number(x) || 0`. Non-finite
  /// input also counts as 0 so the preview never crashes on e.g.
  /// 'Infinity' — submit validation still rejects it server-side.
  static double _previewAmount(String raw) {
    final parsed = double.tryParse(raw.trim());
    if (parsed == null || !parsed.isFinite) return 0;
    return parsed;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(draftOrderProvider, (prev, next) => _prefillIfPristine());

    final billing = ref.watch(orderBillingProvider);
    final notifier = ref.read(orderBillingProvider.notifier);
    final itemsState = ref.watch(orderItemsProvider);
    final methods = ref.watch(dropdownLabelsProvider('payment_method'));

    final total = orderItemsTotal(itemsState.items);
    final balance = orderBalanceDue(
      total,
      _previewAmount(billing.discount),
      _previewAmount(billing.advance),
    );

    final totalPanel = OrderTotalPanel(items: itemsState.items, total: total);
    final form = _form(billing, notifier, methods, balance);

    return WizardCard(
      title: 'Billing',
      description:
          'The total is computed from the order lines — record the '
          'discount, the advance paid now, and how the customer pays.',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 1024) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: totalPanel),
                    const SizedBox(width: 16),
                    Expanded(child: form),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [totalPanel, const SizedBox(height: 16), form],
              );
            },
          ),
          WizardActions(
            error: billing.error ?? itemsState.error,
            hint: 'Balance due = total − discount − advance.',
            children: [
              Opacity(
                opacity: billing.submitting ? 0.5 : 1.0,
                child: AppButton(
                  label: billing.submitting ? 'Saving…' : 'Next →',
                  onTap: billing.submitting
                      ? () {}
                      : () => notifier.submitBilling(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Right panel: discount, advance, payment method, live balance.
  Widget _form(
    OrderBillingState billing,
    OrderBillingNotifier notifier,
    List<String> methods,
    double balance,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _label('Discount', optional: true),
        const SizedBox(height: 6),
        TextFormField(
          controller: _discountController,
          keyboardType: TextInputType.numberWithOptions(
            signed: true,
            decimal: true,
          ),
          decoration: darkInputDecoration(hintText: '0'),
          style: _inputStyle,
          cursorColor: AppColors.neutral100,
        ),
        const SizedBox(height: 16),
        _label('Advance paid now', optional: true),
        const SizedBox(height: 6),
        TextFormField(
          controller: _advanceController,
          keyboardType: TextInputType.numberWithOptions(
            signed: true,
            decimal: true,
          ),
          decoration: darkInputDecoration(hintText: '0'),
          style: _inputStyle,
          cursorColor: AppColors.neutral100,
        ),
        const SizedBox(height: 16),
        _label('Payment method', required: true),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          key: ValueKey(billing.paymentMethod),
          initialValue: billing.paymentMethod.isEmpty
              ? null
              : billing.paymentMethod,
          isExpanded: true,
          items: [
            for (final m in methods)
              DropdownMenuItem(
                value: m,
                child: Text(
                  paymentMethodDisplayLabel(m),
                  style: TextStyle(fontSize: 16, color: AppColors.neutral100),
                ),
              ),
          ],
          onChanged: (v) => notifier.setPaymentMethod(v ?? ''),
          decoration: darkInputDecoration(hintText: 'Choose a method'),
          dropdownColor: AppColors.navy900,
          icon: Icon(Icons.arrow_drop_down, color: AppColors.neutral400),
          style: TextStyle(fontSize: 16, color: AppColors.neutral100),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Balance due',
                style: TextStyle(fontSize: 14, color: AppColors.neutral400),
              ),
              Text(
                formatINR(balance),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  // No red300 token — red400, like the status pills.
                  color: balance < 0 ? AppColors.red400 : AppColors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
