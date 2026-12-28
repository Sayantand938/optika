import '../errors.dart';
import 'common.dart';

/// Professional role of a consultant.
enum ConsultantRole {
  optometrist('Optometrist'),
  ophthalmologist('Ophthalmologist');

  final String label;
  const ConsultantRole(this.label);

  static ConsultantRole fromLabel(String label) => values.firstWhere(
        (e) => e.label == label,
        orElse: () => throw ValidationException('Invalid role: $label'),
      );
}

/// A consultant (optometrist or ophthalmologist) at the optical center.
class Consultant {
  final String id;
  final Salutation salutation;
  final String firstName;
  final String lastName;
  final Gender gender;
  final ConsultantRole role;
  final String phone1;
  final String? phone2;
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
    this.email,
    this.address,
    required this.fees,
  });

  String get fullName => '$firstName $lastName';
}

/// Data required to create or update a [Consultant].
class ConsultantDraft {
  final Salutation salutation;
  final String firstName;
  final String lastName;
  final Gender gender;
  final ConsultantRole role;
  final String phone1;
  final String? phone2;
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
    this.email,
    this.address,
    required this.fees,
  });

  /// Throws [ValidationException] if any business rule is violated.
  void validate() {
    requireNonEmpty('firstName', firstName);
    requireNonEmpty('lastName', lastName);
    requireNonEmpty('phone1', phone1);
    requireValidEmail('email', email);
    if (fees < 0) {
      throw ValidationException('fees must not be negative');
    }
  }
}
