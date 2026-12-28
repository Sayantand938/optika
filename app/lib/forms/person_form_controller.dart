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

  /// WhatsApp-active flags, one per phone number (docs/features/
  /// whatsapp_contact.md). Toggled inline on the phone fields.
  bool phone1HasWhatsapp = false;
  bool phone2HasWhatsapp = false;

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

  /// Toggle the WhatsApp flag for a phone number. Phone 2 can only be
  /// flagged while it has a number — the engine validates the same rule.
  void toggleWhatsapp(int which) {
    if (which == 1) {
      phone1HasWhatsapp = !phone1HasWhatsapp;
    } else {
      if (!phone2HasWhatsapp && phone2.text.trim().isEmpty) return;
      phone2HasWhatsapp = !phone2HasWhatsapp;
    }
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
    bool phone1HasWhatsapp = false,
    bool phone2HasWhatsapp = false,
  }) {
    this.phone1HasWhatsapp = phone1HasWhatsapp;
    this.phone2HasWhatsapp = phone2HasWhatsapp;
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
