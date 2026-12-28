import '../errors.dart';
import 'common.dart';

/// Catalogue category of a frame.
enum FrameCategory {
  frame('Frame'),
  sunglass('Sunglass');

  final String label;
  const FrameCategory(this.label);

  static FrameCategory fromLabel(String label) => values.firstWhere(
        (e) => e.label == label,
        orElse: () =>
            throw ValidationException('Invalid frame category: $label'),
      );
}

/// Material of a frame.
enum FrameMaterial {
  plastic('Plastic'),
  tr90('TR90'),
  shell('SHELL');

  final String label;
  const FrameMaterial(this.label);

  static FrameMaterial fromLabel(String label) => values.firstWhere(
        (e) => e.label == label,
        orElse: () =>
            throw ValidationException('Invalid frame material: $label'),
      );
}

/// Shape of a frame.
enum FrameShape {
  square('Square'),
  round('Round'),
  hexa('Hexa'),
  catEye('Cat Eye');

  final String label;
  const FrameShape(this.label);

  static FrameShape fromLabel(String label) => values.firstWhere(
        (e) => e.label == label,
        orElse: () => throw ValidationException('Invalid frame shape: $label'),
      );
}

/// Colour of a frame.
enum FrameColor {
  red('Red'),
  green('Green'),
  blue('Blue');

  final String label;
  const FrameColor(this.label);

  static FrameColor fromLabel(String label) => values.firstWhere(
        (e) => e.label == label,
        orElse: () => throw ValidationException('Invalid frame color: $label'),
      );
}

/// Warranty period of a frame.
enum WarrantyPeriod {
  threeMonths('3M'),
  sixMonths('6M'),
  oneYear('1Y'),
  eighteenMonths('1.5Y');

  final String label;
  const WarrantyPeriod(this.label);

  static WarrantyPeriod fromLabel(String label) => values.firstWhere(
        (e) => e.label == label,
        orElse: () => throw ValidationException('Invalid warranty: $label'),
      );
}

/// A frame product in the optical center's catalogue.
class Frame {
  final String id;
  final String brandName;
  final String modelCode;
  final String size;
  final FrameCategory frameCategory;
  final Gender gender;
  final FrameMaterial frameMaterial;
  final FrameShape frameShape;
  final FrameColor frameColor;
  final WarrantyPeriod warranty;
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
        frameCategory.label,
        gender.label,
        frameMaterial.label,
        frameShape.label,
        frameColor.label,
        warranty.label,
      ].join(' · ');
}

/// Data required to create or update a [Frame].
///
/// The id is assigned by the persistence layer on create.
class FrameDraft {
  final String brandName;
  final String modelCode;
  final String size;
  final FrameCategory frameCategory;
  final Gender gender;
  final FrameMaterial frameMaterial;
  final FrameShape frameShape;
  final FrameColor frameColor;
  final WarrantyPeriod warranty;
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
