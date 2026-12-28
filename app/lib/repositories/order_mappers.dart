import 'package:engine/engine.dart';

/// Mapping between Supabase rows (snake_case) and engine order models for
/// the app-side Supabase repositories.
///
/// PostgREST returns `date` columns as 'YYYY-MM-DD' strings and `numeric`
/// columns as int/double; [dateOnly] formats DateTimes back for writes.

// ---------- Orders ----------

Order orderFromRow(Map<String, dynamic> row) => Order(
  id: row['id'] as String,
  customerId: row['customer_id'] as String,
  orderDate: DateTime.parse(row['order_date'] as String),
  status: OrderStatus.fromLabel(row['status'] as String),
  notes: row['notes'] as String?,
  createdAt: DateTime.parse(row['created_at'] as String),
  consultantId: row['consultant_id'] as String?,
  consultationDate: row['consultation_date'] == null
      ? null
      : DateTime.parse(row['consultation_date'] as String),
  prescription: _prescriptionFromRow(row),
  orderPrefix: row['order_prefix'] as String,
  orderSeq: row['order_seq'] as int,
  priority: row['priority'] as String,
  discount: (row['discount'] as num).toDouble(),
  advance: (row['advance'] as num).toDouble(),
  paymentMethod: row['payment_method'] as String?,
);

/// Builds the prescription from its seven nullable columns. All-null
/// means "no prescription yet"; a partially-filled row is corrupt data
/// (only possible via direct API writes) and raises a typed error
/// instead of a raw cast TypeError (AGENTS.md Rule 6).
Prescription? _prescriptionFromRow(Map<String, dynamic> row) {
  const cols = [
    'od_sph',
    'od_cyl',
    'od_axis',
    'os_sph',
    'os_cyl',
    'os_axis',
    'pd',
  ];
  final values = [for (final c in cols) row[c]];
  if (values.every((v) => v == null)) return null;
  if (values.any((v) => v == null)) {
    throw ValidationException('Incomplete prescription data on order');
  }
  return Prescription(
    odSph: (row['od_sph'] as num).toDouble(),
    odCyl: (row['od_cyl'] as num).toDouble(),
    odAxis: row['od_axis'] as int,
    osSph: (row['os_sph'] as num).toDouble(),
    osCyl: (row['os_cyl'] as num).toDouble(),
    osAxis: row['os_axis'] as int,
    pd: (row['pd'] as num).toDouble(),
  );
}

/// Row for inserting a new draft order. The id, created_at and the
/// consultant/prescription columns are left to DB defaults.
Map<String, dynamic> orderDraftToRow(OrderDraft d, int seq) => {
  'customer_id': d.customerId,
  'order_date': dateOnly(d.orderDate),
  'status': 'draft',
  'notes': d.notes,
  'order_prefix': d.orderPrefix,
  'order_seq': seq,
  'priority': d.priority,
  'discount': 0,
  'advance': 0,
  'payment_method': null,
};

/// Row update for wizard step 2 (consultation + prescription).
Map<String, dynamic> orderDetailsToRow(OrderDetailsDraft d) => {
  'consultant_id': d.effectiveConsultantId,
  'consultation_date': d.effectiveConsultationDate == null
      ? null
      : dateOnly(d.effectiveConsultationDate!),
  'od_sph': d.prescription.odSph,
  'od_cyl': d.prescription.odCyl,
  'od_axis': d.prescription.odAxis,
  'os_sph': d.prescription.osSph,
  'os_cyl': d.prescription.osCyl,
  'os_axis': d.prescription.osAxis,
  'pd': d.prescription.pd,
};

/// Row update for wizard step 4 (billing amounts).
Map<String, dynamic> orderBillingToRow(OrderBillingDraft d) => {
  'discount': d.discount,
  'advance': d.advance,
  'payment_method': d.paymentMethod,
};

// ---------- Order items ----------

OrderItem orderItemFromRow(Map<String, dynamic> row) => OrderItem(
  id: row['id'] as String,
  orderId: row['order_id'] as String,
  productType: OrderItemType.fromLabel(row['product_type'] as String),
  productId: row['product_id'] as String,
  quantity: row['quantity'] as int,
  unitPrice: (row['unit_price'] as num).toDouble(),
);

Map<String, dynamic> orderItemToRow(
  String orderId,
  OrderItemDraft d,
  double unitPrice,
) => {
  'order_id': orderId,
  'product_type': d.productType.label,
  'product_id': d.productId,
  'quantity': d.quantity,
  'unit_price': unitPrice,
};

// ---------- Dates ----------

/// Formats a DateTime as 'YYYY-MM-DD' (zero-padded) for date columns.
String dateOnly(DateTime d) {
  final month = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$month-$day';
}
