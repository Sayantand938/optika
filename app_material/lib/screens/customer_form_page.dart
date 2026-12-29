import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/customers_provider.dart';
import '../providers/dropdown_options_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/star_rating.dart';

/// Customer form — stock M3 widgets only (TextFormField with an
/// inline WhatsApp toggle, DropdownButtonFormField, FilledButton).
/// Dual mode:
/// no [existing] customer → add (opened from the list FAB, or from
/// the order wizard's combobox with [initialFirstName] prefilled from
/// the search text); with one → edit (opened from the preview
/// screen), prefilled and saving through `replace`. Validation runs
/// through the engine draft (Rule 6: engine throws, the UI shows the
/// clean message). Pops with the saved customer so callers can
/// prefill it on return.
class CustomerFormPage extends ConsumerStatefulWidget {
  const CustomerFormPage({super.key, this.existing, this.initialFirstName});

  /// Null → add mode; non-null → edit mode for this customer.
  final Customer? existing;

  /// Add mode only: prefills the first name (the order wizard passes
  /// the combobox search text when no customer matched).
  final String? initialFirstName;

  @override
  ConsumerState<CustomerFormPage> createState() =>
      _CustomerFormPageState();
}

class _CustomerFormPageState extends ConsumerState<CustomerFormPage> {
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
  var _rating = 0;
  var _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _salutation = e.salutation;
      _firstName.text = e.firstName;
      _lastName.text = e.lastName;
      _gender = e.gender;
      _ageGroup = e.ageGroup;
      _phone1.text = e.phone1;
      _phone2.text = e.phone2 ?? '';
      _phone1WhatsApp = e.phone1HasWhatsapp;
      _phone2WhatsApp = e.phone2HasWhatsapp;
      _email.text = e.email ?? '';
      _address.text = e.address ?? '';
      _rating = e.rating;
    } else if (widget.initialFirstName != null &&
        widget.initialFirstName!.trim().isNotEmpty) {
      // Add mode via the order wizard's combobox: the search text
      // becomes the first name.
      _firstName.text = widget.initialFirstName!.trim();
    }
  }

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
      rating: _rating,
    );
    try {
      final notifier = ref.read(customersProvider.notifier);
      // Pop with the saved customer so callers (the order wizard's
      // inline add flow) can prefill it on return; list/preview
      // callers ignore the result.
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
    final salutations = ref.watch(dropdownLabelsProvider('salutation'));
    final genders = ref.watch(dropdownLabelsProvider('gender'));
    final ageGroups = ref.watch(dropdownLabelsProvider('age_group'));
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Customer' : 'Add Customer'),
      ),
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
              decoration: InputDecoration(
                labelText: 'Phone 1',
                suffixIcon: _whatsAppToggle(
                  _phone1WhatsApp,
                  (v) => setState(() => _phone1WhatsApp = v),
                ),
              ),
              validator: _required,
              keyboardType: TextInputType.phone,
              inputFormatters: phoneInputFormatters,
            )),
            _field(TextFormField(
              controller: _phone2,
              decoration: InputDecoration(
                labelText: 'Phone 2 (optional)',
                suffixIcon: _whatsAppToggle(
                  _phone2WhatsApp,
                  (v) => setState(() => _phone2WhatsApp = v),
                ),
              ),
              keyboardType: TextInputType.phone,
              inputFormatters: phoneInputFormatters,
            )),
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
            _field(InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Rating (loyalty, optional)',
              ),
              child: StarRating(
                value: _rating,
                onChanged: (v) => setState(() => _rating = v),
              ),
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
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.check, size: 18),
                        const SizedBox(width: 8),
                        Text(_isEdit ? 'Save Changes' : 'Save Customer'),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  /// Inline WhatsApp toggle inside the phone field — brand green when
  /// the number is marked WhatsApp-active, muted otherwise. Replaces
  /// the old SwitchListTile rows below the fields.
  Widget _whatsAppToggle(bool value, ValueChanged<bool> onChanged) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: 'WhatsApp',
      icon: FaIcon(
        FontAwesomeIcons.whatsapp,
        size: 20,
        color: value ? whatsappGreen : scheme.onSurfaceVariant,
      ),
      onPressed: () => onChanged(!value),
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
