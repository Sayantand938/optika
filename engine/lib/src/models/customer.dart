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
  /// Whether [phone1] is reachable on WhatsApp.
  final bool phone1HasWhatsapp;
  /// Whether [phone2] is reachable on WhatsApp.
  final bool phone2HasWhatsapp;
  final String? email;
  final String? address;
  /// Loyalty rating, 0–5 stars; 0 means unrated.
  final int rating;

  const Customer({
    required this.id,
    required this.salutation,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.ageGroup,
    required this.phone1,
    this.phone2,
    this.phone1HasWhatsapp = false,
    this.phone2HasWhatsapp = false,
    this.email,
    this.address,
    this.rating = 0,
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
  /// Whether [phone1] is reachable on WhatsApp.
  final bool phone1HasWhatsapp;
  /// Whether [phone2] is reachable on WhatsApp.
  final bool phone2HasWhatsapp;
  final String? email;
  final String? address;
  /// Loyalty rating, 0–5 stars; 0 means unrated.
  final int rating;

  const CustomerDraft({
    required this.salutation,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.ageGroup,
    required this.phone1,
    this.phone2,
    this.phone1HasWhatsapp = false,
    this.phone2HasWhatsapp = false,
    this.email,
    this.address,
    this.rating = 0,
  });

  /// Throws [ValidationException] if any business rule is violated.
  void validate() {
    requireNonEmpty('salutation', salutation);
    requireNonEmpty('firstName', firstName);
    requireNonEmpty('lastName', lastName);
    requireNonEmpty('gender', gender);
    requireNonEmpty('ageGroup', ageGroup);
    requireNonEmpty('phone1', phone1);
    if (phone2HasWhatsapp &&
        (phone2 == null || phone2!.trim().isEmpty)) {
      throw ValidationException(
          'phone2 must not be empty when marked WhatsApp-active');
    }
    requireValidEmail('email', email);
    if (rating < 0 || rating > 5) {
      throw ValidationException('rating must be between 0 and 5 stars');
    }
  }
}
