import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/appointments_provider.dart';
import '../providers/async_value_x.dart';
import '../providers/consultants_provider.dart';
import '../providers/customers_provider.dart';
import '../utils/format.dart';
import '../widgets/customer_combobox.dart';
import 'customer_form_page.dart';

/// Appointment form — stock M3 widgets only, dual mode like the
/// customer form: no [existing] → add (list FAB), with one → edit
/// (preview screen), prefilled and saving through `replace`.
///
/// Fields (owner decision: no time slot yet — date + customer +
/// consultant only; slots return in a later leg):
/// - date: read-only field opening the stock date picker
/// - customer: the shared [CustomerCombobox] (inline add-customer
///   pushes the customer form and prefills the saved customer on
///   return, same as the order wizard)
/// - consultant: stock dropdown
///
/// Validation runs through the engine draft (Rule 6: engine throws,
/// the UI shows the clean message as a SnackBar).
class AppointmentFormPage extends ConsumerStatefulWidget {
  const AppointmentFormPage({super.key, this.existing});

  /// Null → add mode; non-null → edit mode for this appointment.
  final Appointment? existing;

  @override
  ConsumerState<AppointmentFormPage> createState() =>
      _AppointmentFormPageState();
}

class _AppointmentFormPageState extends ConsumerState<AppointmentFormPage> {
  late DateTime _date;
  late final TextEditingController _dateController;
  String? _customerId;
  String? _consultantId;
  var _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _date = e?.date ?? DateTime.now();
    _dateController = TextEditingController(text: formatDate(_date));
    _customerId = e?.customerId;
    _consultantId = e?.consultantId;
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _dateController.text = formatDate(picked);
      });
    }
  }

  Future<void> _addCustomer(String query) async {
    final saved = await Navigator.of(context).push<Customer>(
      MaterialPageRoute<Customer>(
        builder: (_) => CustomerFormPage(initialFirstName: query),
      ),
    );
    if (saved != null && mounted) {
      setState(() => _customerId = saved.id);
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_customerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a customer')),
      );
      return;
    }
    if (_consultantId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a consultant')),
      );
      return;
    }
    setState(() => _saving = true);
    final draft = AppointmentDraft(
      date: _date,
      customerId: _customerId!,
      consultantId: _consultantId!,
      notes: widget.existing?.notes,
    );
    try {
      final notifier = ref.read(appointmentsProvider.notifier);
      final saved = _isEdit
          ? await notifier.replace(widget.existing!.id, draft)
          : await notifier.add(draft);
      if (mounted) Navigator.of(context).pop(saved);
    } on ValidationException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final customers = ref.watch(customersProvider).dataOrEmpty;
    final consultants = ref.watch(consultantsProvider).dataOrEmpty;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Appointment' : 'Add Appointment'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            readOnly: true,
            controller: _dateController,
            decoration: const InputDecoration(
              labelText: 'Date',
              suffixIcon: Icon(Icons.calendar_today_outlined),
            ),
            onTap: _pickDate,
          ),
          const SizedBox(height: 12),
          CustomerCombobox(
            customers: customers,
            selectedId: _customerId,
            onSelected: (id) => setState(() => _customerId = id),
            onAddCustomer: _addCustomer,
            enabled: customers.isNotEmpty,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _consultantId,
            decoration: const InputDecoration(labelText: 'Consultant'),
            items: [
              for (final c in consultants)
                DropdownMenuItem(
                  value: c.id,
                  child: Text('${c.salutation} ${c.firstName} ${c.lastName}'),
                ),
            ],
            onChanged: (v) => setState(() => _consultantId = v),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check, size: 18),
                      const SizedBox(width: 8),
                      Text(_isEdit ? 'Save Changes' : 'Save Appointment'),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
