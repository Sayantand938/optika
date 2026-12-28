import '../errors.dart';
import 'common.dart';
import 'order_item.dart';

/// Data for wizard step 4: the billing amounts applied to a draft order.
///
/// The order total is never typed by the client — it is computed from the
/// order's item lines (see [orderItemsTotal]). [discount] and [advance]
/// are the editable amounts; the balance due is derived
/// (see [orderBalanceDue]) and never stored.
class OrderBillingDraft {
  final double discount;
  final double advance;
  final String paymentMethod;

  const OrderBillingDraft({
    required this.discount,
    required this.advance,
    required this.paymentMethod,
  });

  /// Throws [ValidationException] if any business rule is violated.
  ///
  /// [total] is the order's items total, computed by the repository
  /// from the order's current lines.
  void validate(double total) {
    requireNonEmpty('paymentMethod', paymentMethod);
    // NaN and infinite amounts slip through every comparison below
    // (all NaN comparisons are false) and would be persisted, then
    // crash formatters downstream — reject them up front.
    if (!discount.isFinite) {
      throw ValidationException('discount must be a finite number');
    }
    if (!advance.isFinite) {
      throw ValidationException('advance must be a finite number');
    }
    if (discount < 0) {
      throw ValidationException('discount must not be negative');
    }
    if (advance < 0) {
      throw ValidationException('advance must not be negative');
    }
    if (discount > total) {
      throw ValidationException(
        'discount cannot exceed the order total ($total)',
      );
    }
    if (advance > total - discount) {
      throw ValidationException(
        'advance cannot exceed the balance after discount '
        '(${total - discount})',
      );
    }
  }
}

/// The order total: the sum of all line totals.
double orderItemsTotal(List<OrderItem> items) => items.fold(
      0.0,
      (sum, item) => sum + item.lineTotal,
    );

/// The amount still owed: total − discount − advance.
double orderBalanceDue(double total, double discount, double advance) =>
    total - discount - advance;
