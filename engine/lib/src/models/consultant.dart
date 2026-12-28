import '../errors.dart';
import 'common.dart';

/// A consultant (optometrist or ophthalmologist) at the optical center.
///
/// Dropdown fields (salutation, gender, role) are plain labels managed
/// in Settings — see [Customer] for why they are not enum-typed.
class Consultant {
  final String id;
  final String salutation;
  final String firstName;
  final String lastName;
  final String gender;
  final String role;
  final String phone1;
  final String? phone2;
  /// Whether [phone1] is reachable on WhatsApp.
  final bool phone1HasWhatsapp;
  /// Whether [phone2] is reachable on WhatsApp.
  final bool phone2HasWhatsapp;
  final String? email;
  final String? address;
  final double fees;

  const Consultant({
    required this.id,
    required this.salutation,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.role,
    required this.phone1,
    this.phone2,
    this.phone1HasWhatsapp = false,
    this.phone2HasWhatsapp = false,
    this.email,
    this.address,
    required this.fees,
  });

  String get fullName => '$firstName $lastName';
}

/// Data required to create or update a [Consultant].
class ConsultantDraft {
  final String salutation;
  final String firstName;
  final String lastName;
  final String gender;
  final String role;
  final String phone1;
  final String? phone2;
  /// Whether [phone1] is reachable on WhatsApp.
  final bool phone1HasWhatsapp;
  /// Whether [phone2] is reachable on WhatsApp.
  final bool phone2HasWhatsapp;
  final String? email;
  final String? address;
  final double fees;

  const ConsultantDraft({
    required this.salutation,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.role,
    required this.phone1,
    this.phone2,
    this.phone1HasWhatsapp = false,
    this.phone2HasWhatsapp = false,
    this.email,
    this.address,
    required this.fees,
  });

  /// Throws [ValidationException] if any business rule is violated.
  void validate() {
    requireNonEmpty('salutation', salutation);
    requireNonEmpty('firstName', firstName);
    requireNonEmpty('lastName', lastName);
    requireNonEmpty('gender', gender);
    requireNonEmpty('role', role);
    requireNonEmpty('phone1', phone1);
    if (phone2HasWhatsapp &&
        (phone2 == null || phone2!.trim().isEmpty)) {
      throw ValidationException(
          'phone2 must not be empty when marked WhatsApp-active');
    }
    requireValidEmail('email', email);
    if (fees < 0) {
      throw ValidationException('fees must not be negative');
    }
  }
}
