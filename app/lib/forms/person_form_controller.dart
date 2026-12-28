import 'package:material_ui/material_ui.dart';

/// Shared state for the person forms (customer + consultant): the text
/// controllers plus the salutation/gender selects that both
/// CustomerFormPage.tsx and ConsultantFormPage.tsx have in common.
///
/// A ChangeNotifier so a form rebuilds when a select changes; entity-
/// specific state (age group, role, fees) stays in the form page itself.
class PersonFormController extends ChangeNotifier {
  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final phone1 = TextEditingController();
  final phone2 = TextEditingController();
  final email = TextEditingController();
  final address = TextEditingController();

  /// Dropdown labels (managed in Settings → Dropdowns); plain strings,
  /// not enums — see docs/features/dropdown_management.md.
  String salutation;
  String gender;

  PersonFormController({
    this.salutation = 'Mr.',
    this.gender = 'Male',
  });

  /// Select setters that notify listeners so the form rebuilds.
  void selectSalutation(String value) {
    salutation = value;
    notifyListeners();
  }

  void selectGender(String value) {
    gender = value;
    notifyListeners();
  }

  /// Pre-fills the shared fields when editing an existing record.
  void loadPerson({
    required String salutation,
    required String firstName,
    required String lastName,
    required String gender,
    required String phone1,
    String? phone2,
    String? email,
    String? address,
  }) {
    this.salutation = salutation;
    this.gender = gender;
    this.firstName.text = firstName;
    this.lastName.text = lastName;
    this.phone1.text = phone1;
    this.phone2.text = phone2 ?? '';
    this.email.text = email ?? '';
    this.address.text = address ?? '';
  }

  /// Trims a text field; empty becomes null (ports `trim() || undefined`).
  static String? blankToNull(String text) {
    final trimmed = text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  void dispose() {
    firstName.dispose();
    lastName.dispose();
    phone1.dispose();
    phone2.dispose();
    email.dispose();
    address.dispose();
    super.dispose();
  }
}
