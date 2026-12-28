import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/dropdown_options_provider.dart';
import '../widgets/app_form_field.dart';
import '../widgets/form_grid.dart';
import '../widgets/form_select.dart';
import '../widgets/whatsapp_toggle.dart';
import 'person_form_controller.dart';

/// Compact field builders shared by the form pages (AGENTS.md Rule 3:
/// keeps the pages small and the field lists readable).
({Widget child, bool fullWidth}) selectField(
  String label,
  String value,
  List<String> options,
  ValueChanged<String> onChanged,
) => (
  child: FormSelect(
    label: label,
    value: value,
    options: options,
    onChanged: onChanged,
  ),
  fullWidth: false,
);

({Widget child, bool fullWidth}) inputField(
  String label,
  TextEditingController controller, {
  String? hint,
  bool required = false,
  bool multiline = false,
  bool fullWidth = false,
  TextInputType? keyboardType,
  String? Function(String?)? validator,
  Widget? suffixIcon,
}) => (
  child: AppFormField(
    label: label,
    controller: controller,
    hintText: hint,
    required: required,
    multiline: multiline,
    fullWidth: fullWidth,
    keyboardType: keyboardType,
    validator: validator,
    suffixIcon: suffixIcon,
  ),
  fullWidth: fullWidth,
);

/// The person fields shared by the customer and consultant forms —
/// salutation, gender, first/last name, phone 1/2, email, address.
/// Entity-specific fields (age group, role, fees) are injected through
/// [middleFields], which keeps the React field order and grid pairing:
/// the shared prefix pairs up, then the middle fields flow into the
/// pairing, then the shared suffix.
class PersonFormFields extends ConsumerWidget {
  final PersonFormController controller;
  final List<({Widget child, bool fullWidth})> middleFields;
  final String firstNameHint;
  final String lastNameHint;
  final String phone1Hint;
  final String phone2Hint;
  final String emailHint;

  const PersonFormFields({
    super.key,
    required this.controller,
    required this.firstNameHint,
    required this.lastNameHint,
    required this.phone1Hint,
    required this.phone2Hint,
    required this.emailHint,
    this.middleFields = const [],
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = controller;
    final salutationOptions = ref.watch(dropdownLabelsProvider('salutation'));
    final genderOptions = ref.watch(dropdownLabelsProvider('gender'));
    return FormGrid(
      fields: [
        selectField(
          'Salutation',
          c.salutation,
          salutationOptions,
          (v) => c.selectSalutation(v),
        ),
        selectField(
          'Gender',
          c.gender,
          genderOptions,
          (v) => c.selectGender(v),
        ),
        inputField(
          'First Name',
          c.firstName,
          hint: firstNameHint,
          required: true,
          validator: requiredValidator,
        ),
        inputField(
          'Last Name',
          c.lastName,
          hint: lastNameHint,
          required: true,
          validator: requiredValidator,
        ),
        ...middleFields,
        inputField(
          'Phone 1',
          c.phone1,
          hint: phone1Hint,
          required: true,
          keyboardType: TextInputType.phone,
          validator: requiredValidator,
          suffixIcon: WhatsappToggle(
            active: c.phone1HasWhatsapp,
            onToggle: () => c.toggleWhatsapp(1),
          ),
        ),
        inputField(
          'Phone 2',
          c.phone2,
          hint: phone2Hint,
          keyboardType: TextInputType.phone,
          suffixIcon: WhatsappToggle(
            active: c.phone2HasWhatsapp,
            onToggle: () => c.toggleWhatsapp(2),
          ),
        ),
        inputField(
          'Email',
          c.email,
          hint: emailHint,
          keyboardType: TextInputType.emailAddress,
        ),
        inputField(
          'Address',
          c.address,
          hint: 'Street, city',
          multiline: true,
          fullWidth: true,
        ),
      ],
    );
  }
}
