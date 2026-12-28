import 'package:engine/engine.dart';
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

  Salutation salutation;
  Gender gender;

  PersonFormController({
    this.salutation = Salutation.mr,
    this.gender = Gender.male,
  });

  /// Select setters that notify listeners so the form rebuilds.
  void selectSalutation(Salutation value) {
    salutation = value;
    notifyListeners();
  }

  void selectGender(Gender value) {
    gender = value;
    notifyListeners();
  }

  /// Pre-fills the shared fields when editing an existing record.
  void loadPerson({
    required Salutation salutation,
    required String firstName,
    required String lastName,
    required Gender gender,
    required String phone1,
    String? phone2,
    String? email,
    String? address,
  }) {
    salutation = salutation;
    gender = gender;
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
