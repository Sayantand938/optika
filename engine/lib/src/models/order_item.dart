import '../errors.dart';
import 'common.dart';
import 'frame_snapshot.dart';
import 'lens_snapshot.dart';

/// The kind of product an [OrderItem] line carries.
enum OrderItemType {
  frame('frame'),
  lens('lens');

  final String label;
  const OrderItemType(this.label);

  static OrderItemType fromLabel(String label) => values.firstWhere(
        (e) => e.label == label,
        orElse: () => throw ValidationException('Invalid item type: $label'),
      );
}

/// One line on an order (wizard step 3).
///
/// Per AGENTS.md Rule 14, no stock is ever checked or decremented —
/// quantity lives on the line, never on the product. Frame lines
/// embed a [FrameSnapshot]: frames are typed directly into the
/// wizard and are no longer catalogue entries. Lens lines reference
/// the catalogue lens by [productId] (the "blueprint" link) AND embed
/// a [LensSnapshot] holding the customized values — the catalogue
/// stays clean, old orders stay correct.
///
/// A frame line sets [frame] only (productId and lens are null); a
/// lens line sets [productId] and [lens] (frame is null).
/// [OrderItemDraft.validate] enforces the invariant.
/// A full-eyewear order is simply one frame line plus one lens line.
///
/// [unitPrice] is a snapshot of the price taken when the line is
/// first added, so later price changes never alter existing orders.
class OrderItem {
  final String id;
  final String orderId;
  final OrderItemType productType;
  final String? productId;
  final FrameSnapshot? frame;
  final LensSnapshot? lens;
  final int quantity;
  final double unitPrice;

  const OrderItem({
    required this.id,
    required this.orderId,
    required this.productType,
    required this.quantity,
    required this.unitPrice,
    this.productId,
    this.frame,
    this.lens,
  });

  /// Line total: unit price × quantity.
  double get lineTotal => unitPrice * quantity;
}

/// Data required to add an [OrderItem] line to an order.
///
/// The unit price is resolved by the caller and passed to the
/// repository separately. Re-adding a catalogue lens merges into the
/// existing line only when the product id AND the full lens snapshot
/// match (quantities add up, the original unit price is kept) — a
/// re-pick with different customized values creates a new line.
/// Frame lines embed a snapshot and never merge.
class OrderItemDraft {
  final OrderItemType productType;
  final String? productId;
  final FrameSnapshot? frame;
  final LensSnapshot? lens;
  final int quantity;

  const OrderItemDraft({
    required this.productType,
    required this.quantity,
    this.productId,
    this.frame,
    this.lens,
  });

  /// Throws [ValidationException] if any business rule is violated.
  void validate() {
    requirePositiveQuantity(quantity);
    switch (productType) {
      case OrderItemType.frame:
        if (productId != null) {
          throw ValidationException(
            'frame lines embed a snapshot, not a product id',
          );
        }
        final snapshot = frame;
        if (snapshot == null) {
          throw ValidationException('frame lines require a frame snapshot');
        }
        if (lens != null) {
          throw ValidationException(
            'frame lines cannot carry a lens snapshot',
          );
        }
        snapshot.validate();
      case OrderItemType.lens:
        requireNonEmpty('productId', productId ?? '');
        if (frame != null) {
          throw ValidationException(
            'lens lines reference a product id, not a frame snapshot',
          );
        }
        final snapshot = lens;
        if (snapshot == null) {
          throw ValidationException('lens lines require a lens snapshot');
        }
        snapshot.validate();
    }
  }
}

/// Throws [ValidationException] if [quantity] is below 1.
void requirePositiveQuantity(int quantity) {
  if (quantity < 1) {
    throw ValidationException('quantity must be at least 1');
  }
}

/// Throws [ValidationException] if [unitPrice] is negative.
void requireValidUnitPrice(double unitPrice) {
  if (unitPrice < 0) {
    throw ValidationException('unitPrice must not be negative');
  }
}
