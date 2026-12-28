import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/customers_provider.dart';
import '../providers/dropdown_options_provider.dart';

/// Add-customer form — stock M3 widgets only (TextFormField,
/// DropdownButtonFormField, SwitchListTile, FilledButton). Opened from
/// the customers list FAB; saves through the engine draft validation
/// (Rule 6: engine throws, the UI shows the clean message).
class AddCustomerPage extends ConsumerStatefulWidget {
  const AddCustomerPage({super.key});

  @override
  ConsumerState<AddCustomerPage> createState() => _AddCustomerPageState();
}

class _AddCustomerPageState extends ConsumerState<AddCustomerPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _phone1 = TextEditingController();
  final _phone2 = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  var _salutation = 'Mr.';
  var _gender = 'Male';
  var _ageGroup = 'Adult';
  var _phone1WhatsApp = false;
  var _phone2WhatsApp = false;
  var _saving = false;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone1.dispose();
    _phone2.dispose();
    _email.dispose();
    _address.dispose();
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    final draft = CustomerDraft(
      salutation: _salutation,
      firstName: _firstName.text.trim(),
      lastName: _lastName.text.trim(),
      gender: _gender,
      ageGroup: _ageGroup,
      phone1: _phone1.text.trim(),
      phone2: _phone2.text.trim().isEmpty ? null : _phone2.text.trim(),
      phone1HasWhatsapp: _phone1WhatsApp,
      phone2HasWhatsapp: _phone2WhatsApp,
      email: _email.text.trim().isEmpty ? null : _email.text.trim(),
      address:
          _address.text.trim().isEmpty ? null : _address.text.trim(),
    );
    try {
      await ref.read(customersProvider.notifier).add(draft);
      if (mounted) Navigator.of(context).pop();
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
    final salutations = ref.watch(dropdownLabelsProvider('salutation'));
    final genders = ref.watch(dropdownLabelsProvider('gender'));
    final ageGroups = ref.watch(dropdownLabelsProvider('age_group'));
    return Scaffold(
      appBar: AppBar(title: const Text('Add Customer')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _dropdown('Salutation', salutations, _salutation,
                (v) => setState(() => _salutation = v)),
            _field(TextFormField(
              controller: _firstName,
              decoration: const InputDecoration(labelText: 'First Name'),
              validator: _required,
              textCapitalization: TextCapitalization.words,
            )),
            _field(TextFormField(
              controller: _lastName,
              decoration: const InputDecoration(labelText: 'Last Name'),
              validator: _required,
              textCapitalization: TextCapitalization.words,
            )),
            _dropdown('Gender', genders, _gender,
                (v) => setState(() => _gender = v)),
            _dropdown('Age Group', ageGroups, _ageGroup,
                (v) => setState(() => _ageGroup = v)),
            _field(TextFormField(
              controller: _phone1,
              decoration: const InputDecoration(labelText: 'Phone 1'),
              validator: _required,
              keyboardType: TextInputType.phone,
            )),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Phone 1 on WhatsApp'),
              value: _phone1WhatsApp,
              onChanged: (v) => setState(() => _phone1WhatsApp = v),
            ),
            _field(TextFormField(
              controller: _phone2,
              decoration:
                  const InputDecoration(labelText: 'Phone 2 (optional)'),
              keyboardType: TextInputType.phone,
            )),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Phone 2 on WhatsApp'),
              value: _phone2WhatsApp,
              onChanged: (v) => setState(() => _phone2WhatsApp = v),
            ),
            _field(TextFormField(
              controller: _email,
              decoration:
                  const InputDecoration(labelText: 'Email (optional)'),
              keyboardType: TextInputType.emailAddress,
            )),
            _field(TextFormField(
              controller: _address,
              decoration:
                  const InputDecoration(labelText: 'Address (optional)'),
            )),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save Customer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(Widget child) =>
      Padding(padding: const EdgeInsets.only(bottom: 12), child: child);

  Widget _dropdown(String label, List<String> options, String value,
      ValueChanged<String> onChanged) {
    return _field(DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final o in options)
          DropdownMenuItem(value: o, child: Text(o)),
      ],
      onChanged: (v) => onChanged(v!),
      validator: _required,
    ));
  }
}
