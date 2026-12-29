import '../errors.dart';
import 'common.dart';

/// A lens product in the optical center's catalogue.
///
/// Dropdown fields (lensType, lensMaterial, lensCoating, lensIndex)
/// are plain labels managed in Settings — see [Customer] for why they
/// are not enum-typed.
class Lens {
  final String id;
  final String brandName;
  final String modelCode;
  final String lensType;
  final String lensMaterial;
  final String lensCoating;
  final String lensIndex;
  final double mrp;
  final double offerPrice;
  final String description;

  const Lens({
    required this.id,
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

  /// Auto-generated catalogue summary: the chosen properties
  /// joined with middots. Derived, never stored — it cannot drift
  /// out of sync with the properties it describes.
  String get summary => [
        brandName,
        modelCode,
        lensType,
        lensMaterial,
        lensCoating,
        lensIndex,
      ].join(' · ');
}

/// Data required to create or update a [Lens].
///
/// The id is assigned by the persistence layer on create.
class LensDraft {
  final String brandName;
  final String modelCode;
  final String lensType;
  final String lensMaterial;
  final String lensCoating;
  final String lensIndex;
  final double mrp;
  final double offerPrice;
  final String description;

  const LensDraft({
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
}
