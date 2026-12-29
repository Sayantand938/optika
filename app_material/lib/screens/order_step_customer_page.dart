import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/async_value_x.dart';
import '../providers/customers_provider.dart';
import '../providers/dropdown_options_provider.dart';
import '../providers/order_wizard_provider.dart';
import '../widgets/customer_combobox.dart';
import 'customer_form_page.dart';

/// Wizard step 1 'Customer & Date' — bare design matching the add
/// forms (customer/consultant/product): a plain Form + ListView of
/// TextFormField / DropdownButtonFormField with labelText decorations,
/// inline validators and a full-width FilledButton. No card, no inner
/// titles; engine errors surface as a SnackBar like the add forms.
/// The customer is a searchable combobox with an inline 'Add
/// customer' row that pushes the customer form and prefills the saved
/// customer on return. Writes go through the wizard notifier; Next
/// saves a draft order through the engine's OrderRepository contract
/// and advances to step 2.
class OrderStepCustomerPage extends ConsumerStatefulWidget {
  const OrderStepCustomerPage({super.key});

  @override
  ConsumerState<OrderStepCustomerPage> createState() =>
      _OrderStepCustomerPageState();
}

class _OrderStepCustomerPageState
    extends ConsumerState<OrderStepCustomerPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _orderIdController;
  late final TextEditingController _dateController;
  late final FocusNode _orderIdFocus;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    final s = ref.read(orderWizardProvider);
    _orderIdController = TextEditingController(text: _fullId(s))
      ..addListener(() {
        if (!_syncing) {
          ref
              .read(orderWizardProvider.notifier)
              .setOrderId(_orderIdController.text);
        }
      });
    _dateController = TextEditingController(text: _formatDate(s.orderDate));
    _orderIdFocus = FocusNode()
      ..addListener(() {
        if (!_orderIdFocus.hasFocus) _onOrderIdBlur();
      });

    // Preload the next auto order ID so the field opens showing the
    // full number (e.g. ABC-1) instead of just the prefix. Still fully
    // editable — a manual edit overrides the auto value (the
    // lastAutoSeq guard), and clearing the number re-triggers the
    // auto-fill on blur. Skipped when a number is already assigned
    // (e.g. returning from step 2).
    if (s.orderSeq.trim().isEmpty && s.orderPrefix.trim().isNotEmpty) {
      ref.read(orderWizardProvider.notifier).loadNextSeq();
    }
  }

  @override
  void dispose() {
    _orderIdController.dispose();
    _dateController.dispose();
    _orderIdFocus.dispose();
    super.dispose();
  }

  /// Canonical 'PREFIX-NUMBER' display for the combined Order ID
  /// field — just the prefix while no number is assigned yet.
  String _fullId(OrderWizardState s) {
    final prefix = s.orderPrefix.trim();
    final seq = s.orderSeq.trim();
    return seq.isEmpty ? prefix : '$prefix-$seq';
  }

  /// Blur with no number yet → auto-fill the next seq for the prefix
  /// (loadNextSeq updates state; the build sync refreshes the field
  /// once it resolves, since the field is no longer focused).
  void _onOrderIdBlur() {
    final s = ref.read(orderWizardProvider);
    if (s.orderSeq.trim().isEmpty && s.orderPrefix.trim().isNotEmpty) {
      ref.read(orderWizardProvider.notifier).loadNextSeq();
    }
  }

  /// yyyy-MM-dd, formatted manually (no intl dependency).
  String _formatDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  /// One combined 'PREFIX-NUMBER' input: prefix required; the number
  /// part is optional (empty = auto-assign) but must be a positive
  /// whole number when present.
  String? _orderIdValidator(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Required';
    final dash = t.indexOf('-');
    final prefix = (dash < 0 ? t : t.substring(0, dash)).trim();
    if (prefix.isEmpty) return 'Prefix required, e.g. ABC-101';
    if (dash < 0) return null;
    final seq = t.substring(dash + 1).trim();
    if (seq.isEmpty) return null;
    final parsed = int.tryParse(seq);
    if (parsed == null || parsed < 1 || !RegExp(r'^\d+$').hasMatch(seq)) {
      return 'Number must be a positive whole number, e.g. ABC-101';
    }
    return null;
  }

  Future<void> _next() async {
    if (!_formKey.currentState!.validate()) return;
    final notifier = ref.read(orderWizardProvider.notifier);
    await notifier.submitStepOne();
    // Engine/validation errors surface as a SnackBar, like the add
    // forms; success has already advanced the wizard to step 2.
    final error = ref.read(orderWizardProvider).error;
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  /// Inline 'Add customer' from the combobox: push the customer form
  /// with the search text prefilled as the first name; on save it pops
  /// with the created customer, which we select here — the combobox
  /// shows the name via its selectedId sync.
  Future<void> _addCustomer(String query) async {
    final created = await Navigator.of(context).push<Customer>(
      MaterialPageRoute<Customer>(
        builder: (_) => CustomerFormPage(initialFirstName: query),
      ),
    );
    if (created != null && mounted) {
      ref.read(orderWizardProvider.notifier).setCustomerId(created.id);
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

    // External state -> controllers (loadNextSeq's number, date picks),
    // never while the user edits the Order ID field.
    final fullId = _fullId(wizard);
    if (!_syncing &&
        !_orderIdFocus.hasFocus &&
        _orderIdController.text != fullId) {
      _syncing = true;
      _orderIdController.text = fullId;
      _syncing = false;
    }
    final dateText = _formatDate(wizard.orderDate);
    if (_dateController.text != dateText) _dateController.text = dateText;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _field(CustomerCombobox(
            customers: customers,
            selectedId: wizard.customerId,
            enabled: !loadingCustomers,
            onSelected: (id) => notifier.setCustomerId(id),
            onAddCustomer: _addCustomer,
          )),
          _field(TextFormField(
            controller: _dateController,
            readOnly: true,
            decoration: const InputDecoration(
              labelText: 'Order Date',
              suffixIcon: Icon(Icons.event),
            ),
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
          )),
          _field(DropdownButtonFormField<String>(
            initialValue: wizard.priority,
            decoration: const InputDecoration(labelText: 'Priority'),
            items: [
              for (final p in _priorityOptions(priorities, wizard))
                DropdownMenuItem(
                  value: p,
                  child: Text(priorityDisplayLabel(p)),
                ),
            ],
            onChanged: (v) => notifier.setPriority(v!),
            validator: _required,
          )),
          _field(TextFormField(
            controller: _orderIdController,
            focusNode: _orderIdFocus,
            decoration: const InputDecoration(
              labelText: 'Order ID',
              hintText: 'e.g. ABC-101 — leave the number empty for auto',
            ),
            validator: _orderIdValidator,
          )),
          _field(TextFormField(
            initialValue: wizard.notes,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Notes (optional)',
              alignLabelWithHint: true,
            ),
            onChanged: notifier.setNotes,
          )),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: wizard.submitting ? null : _next,
            child: wizard.submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Next'),
          ),
        ],
      ),
    );
  }

  Widget _field(Widget child) =>
      Padding(padding: const EdgeInsets.only(bottom: 12), child: child);

  /// Priority options for the dropdown — the managed dropdown labels,
  /// guaranteed to contain the current selection.
  List<String> _priorityOptions(
    List<String> priorities,
    OrderWizardState wizard,
  ) {
    if (priorities.isEmpty) return [wizard.priority];
    if (priorities.contains(wizard.priority)) return priorities;
    return [wizard.priority, ...priorities];
  }
}
