import '../errors.dart';
import 'common.dart';
import 'frame_snapshot.dart';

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
/// Per AGENTS.md Rule 14, lens lines reference the catalogue lens by
/// [productId] only — quantity lives on the line, never on the
/// product, and no stock is ever checked or decremented. Frame lines
/// embed a [FrameSnapshot] instead: frames are typed directly into
/// the wizard and are no longer catalogue entries.
///
/// Exactly one of [productId] / [frame] is set, matching
/// [productType]; [OrderItemDraft.validate] enforces the invariant.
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
  });

  /// Line total: unit price × quantity.
  double get lineTotal => unitPrice * quantity;
}

/// Data required to add an [OrderItem] line to an order.
///
/// The unit price is resolved by the caller and passed to the
/// repository separately. Re-adding a catalogue lens that already has
/// a line on the same order merges into that line (quantities add up,
/// the original unit price is kept); frame lines embed a snapshot and
/// never merge — each add creates its own line.
class OrderItemDraft {
  final OrderItemType productType;
  final String? productId;
  final FrameSnapshot? frame;
  final int quantity;

  const OrderItemDraft({
    required this.productType,
    required this.quantity,
    this.productId,
    this.frame,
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
        snapshot.validate();
      case OrderItemType.lens:
        requireNonEmpty('productId', productId ?? '');
        if (frame != null) {
          throw ValidationException(
            'lens lines reference a product id, not a frame snapshot',
          );
        }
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
