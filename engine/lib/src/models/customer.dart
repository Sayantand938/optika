import '../errors.dart';
import 'common.dart';

/// Age group of a customer.
enum AgeGroup {
  child('Child'),
  teen('Teen'),
  adult('Adult'),
  senior('Senior');

  final String label;
  const AgeGroup(this.label);

  static AgeGroup fromLabel(String label) => values.firstWhere(
        (e) => e.label == label,
        orElse: () => throw ValidationException('Invalid age group: $label'),
      );
}

/// A customer of the optical center.
class Customer {
  final String id;
  final Salutation salutation;
  final String firstName;
  final String lastName;
  final Gender gender;
  final AgeGroup ageGroup;
  final String phone1;
  final String? phone2;
  final String? email;
  final String? address;

  const Customer({
    required this.id,
    required this.salutation,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.ageGroup,
    required this.phone1,
    this.phone2,
    this.email,
    this.address,
  });

  String get fullName => '$firstName $lastName';
}

/// Data required to create or update a [Customer].
///
/// The id is assigned by the persistence layer on create.
class CustomerDraft {
  final Salutation salutation;
  final String firstName;
  final String lastName;
  final Gender gender;
  final AgeGroup ageGroup;
  final String phone1;
  final String? phone2;
  final String? email;
  final String? address;

  const CustomerDraft({
    required this.salutation,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.ageGroup,
    required this.phone1,
    this.phone2,
    this.email,
    this.address,
  });

  /// Throws [ValidationException] if any business rule is violated.
  void validate() {
    requireNonEmpty('firstName', firstName);
    requireNonEmpty('lastName', lastName);
    requireNonEmpty('phone1', phone1);
    requireValidEmail('email', email);
  }
}
