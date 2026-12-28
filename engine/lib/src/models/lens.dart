import '../errors.dart';
import 'common.dart';

/// Vision correction type of a lens.
enum LensType {
  singleVision('Single Vision'),
  bifocal('Bifocal'),
  progressive('Progressive');

  final String label;
  const LensType(this.label);

  static LensType fromLabel(String label) => values.firstWhere(
        (e) => e.label == label,
        orElse: () => throw ValidationException('Invalid lens type: $label'),
      );
}

/// Material treatment of a lens.
enum LensMaterial {
  blueCut('Blue Cut'),
  blueCutPg('Blue Cut PG'),
  hardCoat('Hard Coat'),
  photochromatic('Photochromatic');

  final String label;
  const LensMaterial(this.label);

  static LensMaterial fromLabel(String label) => values.firstWhere(
        (e) => e.label == label,
        orElse: () =>
            throw ValidationException('Invalid lens material: $label'),
      );
}

/// Cosmetic coating colour of a lens.
enum LensCoating {
  blue('Blue'),
  green('Green');

  final String label;
  const LensCoating(this.label);

  static LensCoating fromLabel(String label) => values.firstWhere(
        (e) => e.label == label,
        orElse: () => throw ValidationException('Invalid lens coating: $label'),
      );
}

/// A lens product in the optical center's catalogue.
class Lens {
  final String id;
  final String brandName;
  final String modelCode;
  final LensType lensType;
  final LensMaterial lensMaterial;
  final LensCoating lensCoating;
  final double lensIndex;
  final double mrp;
  final double offerPrice;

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
  });

  /// Auto-generated catalogue description: the chosen properties
  /// joined with middots. Derived, never stored — it cannot drift
  /// out of sync with the properties it describes.
  String get description => [
        brandName,
        modelCode,
        lensType.label,
        lensMaterial.label,
        lensCoating.label,
        lensIndex.toStringAsFixed(2),
      ].join(' · ');
}

/// Data required to create or update a [Lens].
///
/// The id is assigned by the persistence layer on create.
class LensDraft {
  final String brandName;
  final String modelCode;
  final LensType lensType;
  final LensMaterial lensMaterial;
  final LensCoating lensCoating;
  final double lensIndex;
  final double mrp;
  final double offerPrice;

  const LensDraft({
    required this.brandName,
    required this.modelCode,
    required this.lensType,
    required this.lensMaterial,
    required this.lensCoating,
    required this.lensIndex,
    required this.mrp,
    required this.offerPrice,
  });

  /// Throws [ValidationException] if any business rule is violated.
  void validate() {
    requireNonEmpty('brandName', brandName);
    requireNonEmpty('modelCode', modelCode);
    if (lensIndex <= 0) {
      throw ValidationException('lensIndex must be greater than 0');
    }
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
