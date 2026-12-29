import '../errors.dart';
import 'common.dart';

/// A frame's full details, embedded directly on an order line.
///
/// Frames are no longer catalogue entries (AGENTS.md Rule 14): the
/// order wizard types them in directly and each frame line stores a
/// snapshot, so later changes never alter existing orders. The
/// dropdown-valued fields (size, category, gender, material, shape,
/// color, warranty) are plain labels managed in Settings — see
/// [Customer] for why they are not enum-typed.
///
/// [notes] is free-text extra notes typed in the wizard. The
/// client-facing summary is generated at display time from [summary]
/// plus [notes] — never stored, so it cannot drift.
class FrameSnapshot {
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
  final String notes;

  const FrameSnapshot({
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
    required this.notes,
  });

  /// Auto-generated summary of the chosen values, joined with
  /// middots in the wizard form's serial order (category first, then
  /// brand, model, size, gender, material, shape, color, warranty —
  /// owner request). Derived; the fallback rendering when the stored
  /// description ([notes]) is empty.
  String get summary => [
        frameCategory,
        brandName,
        modelCode,
        size,
        gender,
        frameMaterial,
        frameShape,
        frameColor,
        warranty,
      ].join(' · ');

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
