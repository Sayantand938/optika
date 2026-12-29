import '../errors.dart';
import 'common.dart';
import 'frame_snapshot.dart';
import 'prescription.dart';

/// Lifecycle status of an order.
///
/// draft, placed and cancelled are set automatically (wizard create,
/// Save Order, the Cancel action); ready and delivered are manual
/// tracking moves made from the order preview (see
/// [OrderRepository.updateStatus]).
enum OrderStatus {
  draft('draft'),
  placed('placed'),
  ready('ready'),
  delivered('delivered'),
  cancelled('cancelled');

  final String label;
  const OrderStatus(this.label);

  static OrderStatus fromLabel(String label) => values.firstWhere(
        (e) => e.label == label,
        orElse: () => throw ValidationException('Invalid order status: $label'),
      );

  /// The three "live" statuses staff move between manually.
  static const manual = {placed, ready, delivered};
}

/// A customer order at the optical center.
///
/// Items are added by later wizard steps; per AGENTS.md Rule 14 lens
/// lines reference the catalogue by id only (never stock) and frame
/// lines embed a [FrameSnapshot] typed directly into the wizard.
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
  final String priority;
  final String? notes;
  final DateTime createdAt;
  final String? consultantId;
  final DateTime? consultationDate;
  final Prescription? prescription;
  final String orderPrefix;
  final int orderSeq;
  final double discount;
  final double advance;
  final String? paymentMethod;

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

  /// Returns a copy with the given fields replaced; any argument left
  /// null keeps the current value. Flows that must CLEAR a nullable
  /// field (walk-in consultation details, header notes) construct a
  /// new [Order] directly instead.
  Order copyWith({
    OrderStatus? status,
    double? discount,
    double? advance,
    String? paymentMethod,
  }) {
    return Order(
      id: id,
      customerId: customerId,
      orderDate: orderDate,
      status: status ?? this.status,
      priority: priority,
      notes: notes,
      createdAt: createdAt,
      consultantId: consultantId,
      consultationDate: consultationDate,
      prescription: prescription,
      orderPrefix: orderPrefix,
      orderSeq: orderSeq,
      discount: discount ?? this.discount,
      advance: advance ?? this.advance,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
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
  final String priority;

  const OrderDraft({
    required this.customerId,
    required this.orderDate,
    this.orderPrefix = 'ABC',
    this.orderSeq,
    this.notes,
    this.priority = 'normal',
  });

  /// Throws [ValidationException] if any business rule is violated.
  void validate() {
    requireNonEmpty('customerId', customerId);
    requireNotFuture('orderDate', orderDate);
    requireNonEmpty('orderPrefix', orderPrefix);
    requireNonEmpty('priority', priority);
    final seq = orderSeq;
    if (seq != null && seq < 1) {
      throw ValidationException('orderSeq must be at least 1');
    }
  }
}

/// Data for editing wizard step 1 (header) on an existing draft order
/// via [OrderRepository.updateHeader]. Unlike [OrderDraft], [orderSeq]
/// is required — an existing order always has a number, and changing
/// it means renumbering the order.
class OrderHeaderDraft {
  final String customerId;
  final DateTime orderDate;
  final String orderPrefix;
  final int orderSeq;
  final String? notes;
  final String priority;

  const OrderHeaderDraft({
    required this.customerId,
    required this.orderDate,
    required this.orderPrefix,
    required this.orderSeq,
    required this.priority,
    this.notes,
  });

  /// Throws [ValidationException] if any business rule is violated.
  void validate() {
    requireNonEmpty('customerId', customerId);
    requireNotFuture('orderDate', orderDate);
    requireNonEmpty('orderPrefix', orderPrefix);
    requireNonEmpty('priority', priority);
    if (orderSeq < 1) {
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
