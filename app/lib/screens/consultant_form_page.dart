import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../forms/person_form_controller.dart';
import '../forms/person_form_fields.dart';
import '../providers/async_value_x.dart';
import '../providers/consultants_provider.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/app_form_field.dart';
import '../widgets/form_actions.dart';
import '../widgets/required_hint.dart';

/// Consultant add/edit form — port of web/src/components/ConsultantFormPage.tsx.
/// Defaults differ from the customer form: salutation Dr., plus the
/// consultant-specific Role and Fees fields injected into the shared
/// person fields. Save goes through the engine's ConsultantRepository
/// contract (Rule 6: the repo validates the draft and surfaces
/// ValidationException, shown as a SnackBar).
class ConsultantFormPage extends ConsumerStatefulWidget {
  final String? editId;
  final VoidCallback onDone;

  const ConsultantFormPage({super.key, this.editId, required this.onDone});

  @override
  ConsumerState<ConsultantFormPage> createState() => _ConsultantFormPageState();
}

class _ConsultantFormPageState extends ConsumerState<ConsultantFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _person = PersonFormController(salutation: Salutation.dr);
  final _fees = TextEditingController();
  var _role = ConsultantRole.optometrist;

  Consultant? get _existing {
    final id = widget.editId;
    if (id == null) return null;
    for (final c in ref.read(consultantsProvider).dataOrEmpty) {
      if (c.id == id) return c;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    final existing = _existing;
    if (existing != null) {
      _person.loadPerson(
        salutation: existing.salutation,
        firstName: existing.firstName,
        lastName: existing.lastName,
        gender: existing.gender,
        phone1: existing.phone1,
        phone2: existing.phone2,
        email: existing.email,
        address: existing.address,
      );
      _role = existing.role;
      _fees.text = existing.fees.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _person.dispose();
    _fees.dispose();
    super.dispose();
  }

  String? _feesValidator(String? value) {
    final required = requiredValidator(value);
    if (required != null) return required;
    final parsed = double.tryParse(value!.trim());
    if (parsed == null) return 'Fees must be a number';
    if (parsed < 0) return 'Fees must not be negative';
    return null;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final p = _person;
    final draft = ConsultantDraft(
      salutation: p.salutation,
      firstName: p.firstName.text.trim(),
      lastName: p.lastName.text.trim(),
      gender: p.gender,
      role: _role,
      phone1: p.phone1.text.trim(),
      phone2: PersonFormController.blankToNull(p.phone2.text),
      email: PersonFormController.blankToNull(p.email.text),
      address: PersonFormController.blankToNull(p.address.text),
      fees: double.parse(_fees.text.trim()),
    );
    final notifier = ref.read(consultantsProvider.notifier);
    final existing = _existing;
    try {
      if (existing != null) {
        await notifier.replace(existing.id, draft);
      } else {
        await notifier.add(draft);
      }
    } on ValidationException catch (e) {
      _showError(e.message);
      return;
    } on NotFoundException catch (e) {
      _showError(e.message);
      return;
    }
    if (!context.mounted) return;
    widget.onDone();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _person,
      builder: (context, _) => _buildForm(context),
    );
  }

  Widget _buildForm(BuildContext context) {
    final existing = _existing;
    return Container(
      color: AppColors.navy950,
      child: SingleChildScrollView(
        padding: context.pagePadding,
        child: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 768),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing != null ? 'Edit Consultant' : 'Add Consultant',
                  style: AppText.h2,
                ),
                const SizedBox(height: 4),
                const RequiredHint(),
                const SizedBox(height: 24),
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PersonFormFields(
                        controller: _person,
                        firstNameHint: 'Vikram',
                        lastNameHint: 'Singh',
                        phone1Hint: '+91 98765 10001',
                        phone2Hint: '+91 98765 10002',
                        emailHint: 'name@optika.com',
                        middleFields: [
                          selectField(
                            'Role',
                            _role.label,
                            [for (final r in ConsultantRole.values) r.label],
                            (v) => setState(
                              () => _role = ConsultantRole.fromLabel(v),
                            ),
                          ),
                          inputField(
                            'Fees (₹)',
                            _fees,
                            hint: '1500',
                            required: true,
                            keyboardType: TextInputType.number,
                            validator: _feesValidator,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      FormActions(
                        saveLabel: existing != null
                            ? 'Save Changes'
                            : 'Save Consultant',
                        onSave: _save,
                        onCancel: widget.onDone,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
