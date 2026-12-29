import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/async_value_x.dart';
import '../providers/customers_provider.dart';
import '../providers/dropdown_options_provider.dart';
import '../providers/order_wizard_provider.dart';
import '../widgets/customer_combobox.dart';
import '../widgets/order_id_fields.dart';
import 'customer_form_page.dart';

/// Wizard step 1 'Customer & Date' — bare design matching the add
/// forms (customer/consultant/product): a plain Form + ListView of
/// TextFormField / DropdownButtonFormField with labelText decorations,
/// inline validators and a full-width FilledButton. No card, no inner
/// titles; engine errors surface as a SnackBar like the add forms.
/// The customer is a searchable combobox with an inline 'Add
/// customer' row that pushes the customer form and prefills the saved
/// customer on return. The Order ID is the side-by-side Prefix /
/// Suffix row (OrderIdFields). Writes go through the wizard notifier;
/// Next saves a draft order through the engine's OrderRepository
/// contract and advances to step 2.
class OrderStepCustomerPage extends ConsumerStatefulWidget {
  const OrderStepCustomerPage({super.key});

  @override
  ConsumerState<OrderStepCustomerPage> createState() =>
      _OrderStepCustomerPageState();
}

class _OrderStepCustomerPageState
    extends ConsumerState<OrderStepCustomerPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _dateController;

  @override
  void initState() {
    super.initState();
    final s = ref.read(orderWizardProvider);
    _dateController = TextEditingController(text: _formatDate(s.orderDate));
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  /// yyyy-MM-dd, formatted manually (no intl dependency).
  String _formatDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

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

    // External state -> date controller (date picks).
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
          _field(const OrderIdFields()),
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
