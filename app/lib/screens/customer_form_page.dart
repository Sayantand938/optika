import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../forms/person_form_controller.dart';
import '../forms/person_form_fields.dart';
import '../providers/async_value_x.dart';
import '../providers/customers_provider.dart';
import '../providers/dropdown_options_provider.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/form_actions.dart';
import '../widgets/not_found_view.dart';
import '../widgets/required_hint.dart';

/// Customer add/edit form — port of web/src/components/CustomerFormPage.tsx.
/// Shared person fields come from [PersonFormFields]; the only
/// customer-specific field is Age Group. Save goes through the engine's
/// CustomerRepository contract (Rule 6: the repo validates the draft and
/// surfaces ValidationException, shown as a SnackBar).
class CustomerFormPage extends ConsumerStatefulWidget {
  final String? editId;
  final VoidCallback onDone;

  const CustomerFormPage({super.key, this.editId, required this.onDone});

  @override
  ConsumerState<CustomerFormPage> createState() => _CustomerFormPageState();
}

class _CustomerFormPageState extends ConsumerState<CustomerFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _person = PersonFormController();
  var _ageGroup = 'Adult';

  Customer? get _existing {
    final id = widget.editId;
    if (id == null) return null;
    for (final c in ref.read(customersProvider).dataOrEmpty) {
      if (c.id == id) return c;
    }
    return null;
  }

  String? _loadedForId;

  /// Loads the edit target into the form controllers once per record.
  /// Called from build (not initState) so an edit form opened while the
  /// list is still loading fills correctly once the data arrives.
  void _loadExisting(Customer existing) {
    _person.loadPerson(
      salutation: existing.salutation,
      firstName: existing.firstName,
      lastName: existing.lastName,
      gender: existing.gender,
      phone1: existing.phone1,
      phone2: existing.phone2,
      email: existing.email,
      address: existing.address,
      phone1HasWhatsapp: existing.phone1HasWhatsapp,
      phone2HasWhatsapp: existing.phone2HasWhatsapp,
    );
    _ageGroup = existing.ageGroup;
    _loadedForId = existing.id;
  }

  @override
  void dispose() {
    _person.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final p = _person;
    final draft = CustomerDraft(
      salutation: p.salutation,
      firstName: p.firstName.text.trim(),
      lastName: p.lastName.text.trim(),
      gender: p.gender,
      ageGroup: _ageGroup,
      phone1: p.phone1.text.trim(),
      phone2: PersonFormController.blankToNull(p.phone2.text),
      email: PersonFormController.blankToNull(p.email.text),
      address: PersonFormController.blankToNull(p.address.text),
      phone1HasWhatsapp: p.phone1HasWhatsapp,
      phone2HasWhatsapp: p.phone2HasWhatsapp,
    );
    final notifier = ref.read(customersProvider.notifier);
    final existing = _existing;
    // Not-found guard: an edit id that resolves to nothing must never
    // fall through to add() (React shows "Customer not found." instead).
    if (widget.editId != null && existing == null) return;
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
    if (widget.editId != null) {
      final listAsync = ref.watch(customersProvider);
      if (listAsync.isLoading && !listAsync.hasValue) {
        return Container(
          color: AppColors.navy950,
          child: const Center(child: CircularProgressIndicator()),
        );
      }
      final existing = _existing;
      if (existing == null) {
        return NotFoundView(
          message: 'Customer not found.',
          onBack: widget.onDone,
        );
      }
      if (_loadedForId != existing.id) _loadExisting(existing);
    }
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
                  existing != null ? 'Edit Customer' : 'Add Customer',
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
                        firstNameHint: 'Rajesh',
                        lastNameHint: 'Kumar',
                        phone1Hint: '+91 98765 43210',
                        phone2Hint: '+91 91234 56780',
                        emailHint: 'name@example.com',
                        middleFields: [
                          selectField(
                            'Age Group',
                            _ageGroup,
                            ref.watch(dropdownLabelsProvider('age_group')),
                            (v) => setState(
                              () => _ageGroup = v,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      FormActions(
                        saveLabel: existing != null
                            ? 'Save Changes'
                            : 'Save Customer',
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
