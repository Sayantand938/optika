import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/async_value_x.dart';
import '../providers/customers_provider.dart';
import '../providers/dropdown_options_provider.dart';
import '../providers/order_wizard_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_form_field.dart';
import '../widgets/customer_combobox.dart';
import '../widgets/form_grid.dart';
import '../widgets/wizard_actions.dart';
import '../widgets/wizard_card.dart';

/// Wizard step 1 "Customer & Date" — port of
/// web/src/components/OrderStepCustomer.tsx (mid-wizard "create new
/// customer" deferred, not ported). Writes go through the notifier.
class OrderStepCustomer extends ConsumerStatefulWidget {
  const OrderStepCustomer({super.key});

  @override
  ConsumerState<OrderStepCustomer> createState() => _OrderStepCustomerState();
}

class _OrderStepCustomerState extends ConsumerState<OrderStepCustomer> {
  late final TextEditingController _prefixController;
  late final TextEditingController _seqController;
  late final TextEditingController _notesController;
  late final TextEditingController _dateController;
  late final FocusNode _prefixFocus;
  late final FocusNode _seqFocus;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    final s = ref.read(orderWizardProvider);
    final notifier = ref.read(orderWizardProvider.notifier);
    _prefixController = _wired(s.orderPrefix, notifier.setOrderPrefix);
    _seqController = _wired(s.orderSeq, notifier.setOrderSeq);
    _notesController = _wired(s.notes, notifier.setNotes);
    _dateController = TextEditingController(text: _formatDate(s.orderDate));
    _prefixFocus = FocusNode()..addListener(_onPrefixFocusChanged);
    _seqFocus = FocusNode();
  }

  /// Controller whose edits push to the notifier; _syncing guards
  /// against listener feedback during build-time syncs.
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
    _prefixController.dispose();
    _seqController.dispose();
    _notesController.dispose();
    _dateController.dispose();
    _prefixFocus.dispose();
    _seqFocus.dispose();
    super.dispose();
  }

  /// yyyy-MM-dd, formatted manually (no intl dependency).
  String _formatDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  TextStyle get _inputStyle =>
      TextStyle(fontSize: 16, color: AppColors.neutral100);

  TextStyle get _previewStyle => TextStyle(
    fontFamily: 'monospace',
    fontSize: 14,
    color: AppColors.neutral400,
  );

  /// AppText.label + optional " *" required star.
  Widget _label(String text, {bool required = false}) =>
      Text('$text${required ? ' *' : ''}', style: AppText.label);

  /// Prefix focus loss triggers the next-sequence-number fetch.
  void _onPrefixFocusChanged() {
    if (!_prefixFocus.hasFocus) {
      ref.read(orderWizardProvider.notifier).loadNextSeq();
    }
  }

  @override
  Widget build(BuildContext context) {
    final wizard = ref.watch(orderWizardProvider);
    final notifier = ref.read(orderWizardProvider.notifier);
    final customersAsync = ref.watch(customersProvider);
    final customers = customersAsync.dataOrEmpty;
    final loadingCustomers = customersAsync.isLoading;
    final priorities = ref.watch(dropdownLabelsProvider('order_priority'));

    // External state -> seq controller (e.g. loadNextSeq's number),
    // never while the user edits the seq field.
    if (!_syncing &&
        !_seqFocus.hasFocus &&
        _seqController.text != wizard.orderSeq) {
      _syncing = true;
      _seqController.text = wizard.orderSeq;
      _syncing = false;
    }
    final dateText = _formatDate(wizard.orderDate);
    if (_dateController.text != dateText) _dateController.text = dateText;

    final enabled = !wizard.submitting && !loadingCustomers;
    final notesField = AppFormField(
      label: 'Notes',
      controller: _notesController,
      multiline: true,
      fullWidth: true,
      hintText: 'Optional — e.g. prefers morning pickup',
    );
    final submitButton = Opacity(
      opacity: enabled ? 1.0 : 0.5,
      child: AppButton(
        label: wizard.submitting ? 'Saving...' : 'Next →',
        onTap: enabled ? () => notifier.submitStepOne() : () {},
      ),
    );

    return WizardCard(
      title: 'Customer & order details',
      description:
          'Who this order is for, when it was placed, and how urgent it is.',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _label('Customer', required: true),
          const SizedBox(height: 6),
          CustomerCombobox(
            customers: customers,
            value: wizard.customerId,
            onChanged: notifier.setCustomerId,
            enabled: !loadingCustomers,
            hintText: loadingCustomers
                ? 'Loading customers...'
                : 'Search customers...',
          ),
          const SizedBox(height: 16),
          FormGrid(
            fields: [
              (child: _orderDateField(wizard), fullWidth: false),
              (child: _priorityField(wizard, priorities), fullWidth: false),
              (child: _orderIdField(wizard), fullWidth: true),
              (child: notesField, fullWidth: true),
            ],
          ),
          WizardActions(
            error: wizard.error,
            hint: 'Saves a draft order — you can continue it later.',
            children: [submitButton],
          ),
        ],
      ),
    );
  }

  Widget _orderDateField(OrderWizardState wizard) {
    final notifier = ref.read(orderWizardProvider.notifier);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Order Date', required: true),
        const SizedBox(height: 6),
        TextFormField(
          controller: _dateController,
          readOnly: true,
          decoration: darkInputDecoration(readOnly: true),
          style: TextStyle(fontSize: 16, color: AppColors.neutral300),
          onTap: () async {
            // Engine rule: the order date must not be in the future.
            final picked = await showDatePicker(
              context: context,
              initialDate: wizard.orderDate,
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
            );
            if (picked != null) notifier.setOrderDate(picked);
          },
        ),
      ],
    );
  }

  /// Segmented priority buttons; display labels come from
  /// [priorityDisplayLabel] (the React PRIORITY_LABELS map with raw
  /// fallback for managed labels).
  Widget _priorityField(OrderWizardState wizard, List<String> priorities) {
    final selected = wizard.priority;

    Widget button(String p) {
      final isSelected = p == selected;
      return InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => ref.read(orderWizardProvider.notifier).setPriority(p),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.navy700 : null,
            border: isSelected ? null : Border.all(color: AppColors.navy800),
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected ? AppDecorations.shadowMd : null,
          ),
          child: Text(
            priorityDisplayLabel(p),
            style: TextStyle(
              fontSize: 14,
              color: isSelected ? AppColors.neutral100 : AppColors.neutral400,
            ),
          ),
        ),
      );
    }

    final buttons = [
      for (var i = 0; i < priorities.length; i++) ...[
        if (i > 0) const SizedBox(width: 8),
        Expanded(child: button(priorities[i])),
      ],
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Priority', style: AppText.label),
        const SizedBox(height: 6),
        Row(children: buttons),
      ],
    );
  }

  Widget _orderIdField(OrderWizardState wizard) {
    final prefix = wizard.orderPrefix.trim();
    final seq = wizard.orderSeq.trim();
    final prefixPreview = prefix.isEmpty ? 'ABC' : prefix;
    final seqPreview = seq.isEmpty ? '...' : seq;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Order ID *', style: AppText.label),
        const SizedBox(height: 6),
        Row(
          children: [
            SizedBox(
              width: 96,
              child: TextFormField(
                controller: _prefixController,
                focusNode: _prefixFocus,
                decoration: darkInputDecoration(hintText: 'ABC'),
                style: _inputStyle,
                cursorColor: AppColors.neutral100,
              ),
            ),
            const Text(' - '),
            SizedBox(
              width: 80,
              child: TextFormField(
                controller: _seqController,
                focusNode: _seqFocus,
                keyboardType: TextInputType.number,
                decoration: darkInputDecoration(hintText: 'auto'),
                style: _inputStyle,
                cursorColor: AppColors.neutral100,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text('$prefixPreview-$seqPreview', style: _previewStyle),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Number auto-fills from the last order with this prefix — '
          'edit either part, or clear the number to auto-assign on save.',
          style: TextStyle(fontSize: 12, color: AppColors.neutral600),
        ),
      ],
    );
  }
}
