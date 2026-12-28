import '../errors.dart';
import 'common.dart';

/// The kind of catalogue product an [OrderItem] references.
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

/// One line on an order (wizard step 3): a catalogue product reference
/// plus a quantity.
///
/// Per AGENTS.md Rule 14 the line references the product by id only —
/// quantity lives on the line, never on the product, and no stock is
/// ever checked or decremented (products have infinite availability).
/// A full-eyewear order is simply one frame line plus one lens line.
///
/// [unitPrice] is a snapshot of the product's offer price taken when the
/// line is first added, so later catalogue price changes never alter
/// existing orders.
class OrderItem {
  final String id;
  final String orderId;
  final OrderItemType productType;
  final String productId;
  final int quantity;
  final double unitPrice;

  const OrderItem({
    required this.id,
    required this.orderId,
    required this.productType,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
  });

  /// Line total: unit price × quantity.
  double get lineTotal => unitPrice * quantity;
}

/// Data required to add an [OrderItem] line to an order.
///
/// The unit price is resolved by the caller (the product's current offer
/// price) and passed to the repository separately. Re-adding a product
/// that already has a line on the same order merges into that line
/// (quantities add up, the original unit price is kept).
class OrderItemDraft {
  final OrderItemType productType;
  final String productId;
  final int quantity;

  const OrderItemDraft({
    required this.productType,
    required this.productId,
    required this.quantity,
  });

  /// Throws [ValidationException] if any business rule is violated.
  void validate() {
    requireNonEmpty('productId', productId);
    requirePositiveQuantity(quantity);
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
