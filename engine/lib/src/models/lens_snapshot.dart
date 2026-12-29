import '../errors.dart';
import 'common.dart';

/// A lens's full details, embedded on an order line next to the
/// catalogue product id (the "blueprint" link).
///
/// Lenses stay catalogue entries (AGENTS.md Rule 14): the wizard
/// filters the catalogue, picks a lens, then customizes the typeable
/// (non-dropdown) fields. The customized values are stored in this
/// snapshot on the order line — never written back as new catalogue
/// products — so the catalogue stays clean and old orders stay
/// correct even if the catalogue lens is edited later.
///
/// The dropdown-valued fields (type, material, coating, index) are
/// plain labels managed in Settings — see [Customer] for why they are
/// not enum-typed.
///
/// Equality compares every field: two order lines merge only when
/// both the product id and the full snapshot match.
class LensSnapshot {
  final String brandName;
  final String modelCode;
  final String lensType;
  final String lensMaterial;
  final String lensCoating;
  final String lensIndex;
  final double mrp;
  final double offerPrice;
  final String description;

  const LensSnapshot({
    required this.brandName,
    required this.modelCode,
    required this.lensType,
    required this.lensMaterial,
    required this.lensCoating,
    required this.lensIndex,
    required this.mrp,
    required this.offerPrice,
    required this.description,
  });

  /// Auto-generated summary of the chosen values, joined with
  /// middots. Derived, never stored — rendered at display time.
  String get summary => [
        brandName,
        modelCode,
        lensType,
        lensMaterial,
        lensCoating,
        lensIndex,
      ].join(' · ');

  /// Throws [ValidationException] if any business rule is violated.
  void validate() {
    requireNonEmpty('brandName', brandName);
    requireNonEmpty('modelCode', modelCode);
    requireNonEmpty('lensType', lensType);
    requireNonEmpty('lensMaterial', lensMaterial);
    requireNonEmpty('lensCoating', lensCoating);
    requireNonEmpty('lensIndex', lensIndex);
    if (mrp <= 0) {
      throw ValidationException('mrp must be greater than 0');
    }
    if (offerPrice < 0) {
      throw ValidationException('offerPrice must not be negative');
    }
    if (offerPrice > mrp) {
      throw ValidationException('offerPrice must not exceed mrp');
    }
  }

  @override
  bool operator ==(Object other) =>
      other is LensSnapshot &&
      other.brandName == brandName &&
      other.modelCode == modelCode &&
      other.lensType == lensType &&
      other.lensMaterial == lensMaterial &&
      other.lensCoating == lensCoating &&
      other.lensIndex == lensIndex &&
      other.mrp == mrp &&
      other.offerPrice == offerPrice &&
      other.description == description;

  @override
  int get hashCode => Object.hash(
        brandName,
        modelCode,
        lensType,
        lensMaterial,
        lensCoating,
        lensIndex,
        mrp,
        offerPrice,
        description,
      );
}
