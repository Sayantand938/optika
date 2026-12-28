import '../errors.dart';
import 'common.dart';
import 'order_billing.dart';
import 'prescription.dart';

/// Lifecycle status of an order.
enum OrderStatus {
  draft('draft'),
  confirmed('confirmed'),
  cancelled('cancelled');

  final String label;
  const OrderStatus(this.label);

  static OrderStatus fromLabel(String label) => values.firstWhere(
        (e) => e.label == label,
        orElse: () => throw ValidationException('Invalid order status: $label'),
      );
}

/// Fulfilment priority of an order — a plain label for the staff,
/// with no pricing or workflow effect (docs/features/order_wizard.md v5).
enum OrderPriority {
  normal('normal'),
  urgent('urgent');

  final String label;
  const OrderPriority(this.label);

  static OrderPriority fromLabel(String label) => values.firstWhere(
        (e) => e.label == label,
        orElse: () => throw ValidationException('Invalid order priority: $label'),
      );
}

/// A customer order at the optical center.
///
/// Items (frames/lenses) are added by later wizard steps; per AGENTS.md
/// Rule 14 they will reference catalogue products by id only, never stock.
///
/// Step 2 fields (consultantId, consultationDate, prescription) are null
/// until the consultation step is completed; walk-in orders keep the
/// consultant and consultation date null permanently.
///
/// Items (frames/lenses) live in [OrderItem] lines (wizard step 3) and the
/// billing amounts (step 4) on this row; both stay editable only while the
/// order is a draft (see [ensureOrderEditable]).
///
/// The client-facing order ID is [orderNumber] — a user-editable prefix
/// plus a per-prefix sequence number (docs/features/order_wizard.md).
class Order {
  final String id;
  final String customerId;
  final DateTime orderDate;
  final OrderStatus status;
  final OrderPriority priority;
  final String? notes;
  final DateTime createdAt;
  final String? consultantId;
  final DateTime? consultationDate;
  final Prescription? prescription;
  final String orderPrefix;
  final int orderSeq;
  final double discount;
  final double advance;
  final PaymentMethod? paymentMethod;

  const Order({
    required this.id,
    required this.customerId,
    required this.orderDate,
    required this.status,
    required this.priority,
    required this.createdAt,
    required this.orderPrefix,
    required this.orderSeq,
    required this.discount,
    required this.advance,
    required this.paymentMethod,
    this.notes,
    this.consultantId,
    this.consultationDate,
    this.prescription,
  });

  /// The client-facing order ID, e.g. `ABC-6`.
  String get orderNumber => '$orderPrefix-$orderSeq';
}

/// Data required to create an [Order].
///
/// The id and createdAt are assigned by the persistence layer on create;
/// new orders always start in [OrderStatus.draft]. [orderSeq] may be null,
/// in which case the persistence layer auto-assigns the next sequence
/// number for [orderPrefix] (max existing + 1, or 1 for a new prefix).
class OrderDraft {
  final String customerId;
  final DateTime orderDate;
  final String orderPrefix;
  final int? orderSeq;
  final String? notes;
  final OrderPriority priority;

  const OrderDraft({
    required this.customerId,
    required this.orderDate,
    this.orderPrefix = 'ABC',
    this.orderSeq,
    this.notes,
    this.priority = OrderPriority.normal,
  });

  /// Throws [ValidationException] if any business rule is violated.
  void validate() {
    requireNonEmpty('customerId', customerId);
    requireNotFuture('orderDate', orderDate);
    requireNonEmpty('orderPrefix', orderPrefix);
    final seq = orderSeq;
    if (seq != null && seq < 1) {
      throw ValidationException('orderSeq must be at least 1');
    }
  }
}

/// Data for wizard step 2: the consultation (or walk-in) plus the
/// prescription. Applied to an existing draft order via
/// [OrderRepository.updateDetails].
class OrderDetailsDraft {
  final bool walkIn;
  final String? consultantId;
  final DateTime? consultationDate;
  final PrescriptionDraft prescription;

  const OrderDetailsDraft({
    required this.walkIn,
    required this.prescription,
    this.consultantId,
    this.consultationDate,
  });

  /// The consultant to store — always null for walk-in orders.
  String? get effectiveConsultantId => walkIn ? null : consultantId;

  /// The consultation date to store — always null for walk-in orders.
  DateTime? get effectiveConsultationDate =>
      walkIn ? null : consultationDate;

  /// Throws [ValidationException] if any business rule is violated.
  void validate() {
    prescription.validate();
    if (walkIn) return; // consultant + consultation date stay null
    requireNonEmpty('consultantId', consultantId ?? '');
    final date = consultationDate;
    if (date == null) {
      throw ValidationException('consultationDate is required');
    }
    requireNotFuture('consultationDate', date);
  }
}
