import '../errors.dart';
import 'common.dart';

/// A customer of the optical center.
///
/// Dropdown fields (salutation, gender, ageGroup) are plain labels:
/// the option lists are managed in Settings (docs/features/
/// dropdown_management.md), so the engine cannot enum-type them.
/// Membership in the effective list is enforced by the repository
/// layer; [CustomerDraft.validate] requires non-empty labels.
class Customer {
  final String id;
  final String salutation;
  final String firstName;
  final String lastName;
  final String gender;
  final String ageGroup;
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
  final String salutation;
  final String firstName;
  final String lastName;
  final String gender;
  final String ageGroup;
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
    requireNonEmpty('salutation', salutation);
    requireNonEmpty('firstName', firstName);
    requireNonEmpty('lastName', lastName);
    requireNonEmpty('gender', gender);
    requireNonEmpty('ageGroup', ageGroup);
    requireNonEmpty('phone1', phone1);
    requireValidEmail('email', email);
  }
}
