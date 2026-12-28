import '../errors.dart';
import 'common.dart';

/// A frame product in the optical center's catalogue.
///
/// Dropdown fields (frameCategory, gender, frameMaterial, frameShape,
/// frameColor, warranty) are plain labels managed in Settings — see
/// [Customer] for why they are not enum-typed.
class Frame {
  final String id;
  final String brandName;
  final String modelCode;
  final String size;
  final String frameCategory;
  final String gender;
  final String frameMaterial;
  final String frameShape;
  final String frameColor;
  final String warranty;
  final double mrp;
  final double offerPrice;

  const Frame({
    required this.id,
    required this.brandName,
    required this.modelCode,
    required this.size,
    required this.frameCategory,
    required this.gender,
    required this.frameMaterial,
    required this.frameShape,
    required this.frameColor,
    required this.warranty,
    required this.mrp,
    required this.offerPrice,
  });

  /// Auto-generated catalogue description: the chosen properties
  /// joined with middots. Derived, never stored — it cannot drift
  /// out of sync with the properties it describes.
  String get description => [
        brandName,
        modelCode,
        size,
        frameCategory,
        gender,
        frameMaterial,
        frameShape,
        frameColor,
        warranty,
      ].join(' · ');
}

/// Data required to create or update a [Frame].
///
/// The id is assigned by the persistence layer on create.
class FrameDraft {
  final String brandName;
  final String modelCode;
  final String size;
  final String frameCategory;
  final String gender;
  final String frameMaterial;
  final String frameShape;
  final String frameColor;
  final String warranty;
  final double mrp;
  final double offerPrice;

  const FrameDraft({
    required this.brandName,
    required this.modelCode,
    required this.size,
    required this.frameCategory,
    required this.gender,
    required this.frameMaterial,
    required this.frameShape,
    required this.frameColor,
    required this.warranty,
    required this.mrp,
    required this.offerPrice,
  });

  /// Throws [ValidationException] if any business rule is violated.
  void validate() {
    requireNonEmpty('brandName', brandName);
    requireNonEmpty('modelCode', modelCode);
    requireNonEmpty('size', size);
    requireNonEmpty('frameCategory', frameCategory);
    requireNonEmpty('gender', gender);
    requireNonEmpty('frameMaterial', frameMaterial);
    requireNonEmpty('frameShape', frameShape);
    requireNonEmpty('frameColor', frameColor);
    requireNonEmpty('warranty', warranty);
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
