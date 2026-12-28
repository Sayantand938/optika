import '../errors.dart';
import 'order_item.dart';

/// How the customer pays for an order (wizard step 4).
enum PaymentMethod {
  cash('cash'),
  upi('upi'),
  card('card');

  final String label;
  const PaymentMethod(this.label);

  static PaymentMethod fromLabel(String label) => values.firstWhere(
        (e) => e.label == label,
        orElse: () =>
            throw ValidationException('Invalid payment method: $label'),
      );
}

/// Data for wizard step 4: the billing amounts applied to a draft order.
///
/// The order total is never typed by the client — it is computed from the
/// order's item lines (see [orderItemsTotal]). [discount] and [advance]
/// are the editable amounts; the balance due is derived
/// (see [orderBalanceDue]) and never stored.
class OrderBillingDraft {
  final double discount;
  final double advance;
  final PaymentMethod paymentMethod;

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
