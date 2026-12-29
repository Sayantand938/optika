import '../errors.dart';
import 'common.dart';

/// The optical shop's own details — a single singleton record (one
/// shop per installation), edited from the Shop destination.
///
/// Name, owner name, phone 1 and the GST number are required;
/// phone 2, email and address are optional (owner decision).
class ShopDetails {
  final String id;
  final String name;
  final String ownerName;
  final String phone1;
  final String? phone2;
  final String? email;
  final String? address;
  final String gstNumber;

  const ShopDetails({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.phone1,
    this.phone2,
    this.email,
    this.address,
    required this.gstNumber,
  });
}

/// Data required to create or update the [ShopDetails] singleton.
class ShopDetailsDraft {
  final String name;
  final String ownerName;
  final String phone1;
  final String? phone2;
  final String? email;
  final String? address;
  final String gstNumber;

  const ShopDetailsDraft({
    required this.name,
    required this.ownerName,
    required this.phone1,
    this.phone2,
    this.email,
    this.address,
    required this.gstNumber,
  });

  /// GST numbers are stored uppercased (GSTINs are uppercase by
  /// convention); the normalized value is what validation sees and
  /// what repositories persist.
  String get normalizedGst => gstNumber.trim().toUpperCase();

  /// Throws [ValidationException] if any business rule is violated.
  void validate() {
    requireNonEmpty('name', name);
    requireNonEmpty('ownerName', ownerName);
    requireNonEmpty('phone1', phone1);
    requireValidEmail('email', email);
    // GSTIN: 15 uppercase alphanumeric characters. The structural
    // semantics (state code, PAN, check digit) are deliberately not
    // enforced — a typo-level check only.
    final gst = normalizedGst;
    if (gst.isEmpty) {
      throw ValidationException('gstNumber must not be empty');
    }
    if (!RegExp(r'^[0-9A-Z]{15}$').hasMatch(gst)) {
      throw ValidationException(
        'GST number must be 15 letters/digits (e.g. 29ABCDE1234F1Z5)',
      );
    }
  }
}
