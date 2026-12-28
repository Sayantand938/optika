import 'package:engine/engine.dart';

import 'mappers.dart'
    show dateOnly, requiredDate, requiredNum, requiredString;

/// Order mapping between Supabase rows (snake_case), engine models, and
/// the public API JSON (camelCase). Split from mappers.dart to keep every
/// file under the 300-line limit (AGENTS.md Rule 3); shared input helpers
/// (requiredString/requiredNum/requiredDate/dateOnly) stay in mappers.dart.

// ---------- Orders ----------

Order orderFromRow(Map<String, dynamic> row) => Order(
      id: row['id'] as String,
      customerId: row['customer_id'] as String,
      orderDate: DateTime.parse(row['order_date'] as String),
      status: OrderStatus.fromLabel(row['status'] as String),
      priority: OrderPriority.fromLabel(row['priority'] as String),
      notes: row['notes'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
      consultantId: row['consultant_id'] as String?,
      consultationDate: row['consultation_date'] == null
          ? null
          : DateTime.parse(row['consultation_date'] as String),
      prescription: _prescriptionFromRow(row),
      orderPrefix: row['order_prefix'] as String,
      orderSeq: row['order_seq'] as int,
      discount: (row['discount'] as num).toDouble(),
      advance: (row['advance'] as num).toDouble(),
      paymentMethod: row['payment_method'] == null
          ? null
          : PaymentMethod.fromLabel(row['payment_method'] as String),
    );

Prescription? _prescriptionFromRow(Map<String, dynamic> row) {
  if (row['od_sph'] == null) return null;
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

Map<String, dynamic> prescriptionToApi(Prescription p) => {
      'odSph': p.odSph,
      'odCyl': p.odCyl,
      'odAxis': p.odAxis,
      'osSph': p.osSph,
      'osCyl': p.osCyl,
      'osAxis': p.osAxis,
      'pd': p.pd,
    };

/// [seq] is the resolved sequence number (auto-assigned by the repository
/// when the draft did not specify one).
Map<String, dynamic> orderDraftToRow(OrderDraft d, int seq) => {
      'customer_id': d.customerId,
      'order_date': dateOnly(d.orderDate),
      'order_prefix': d.orderPrefix,
      'order_seq': seq,
      'priority': d.priority.label,
      'notes': d.notes,
    };

Map<String, dynamic> orderToApi(Order o) => {
      'id': o.id,
      'customerId': o.customerId,
      'orderDate': dateOnly(o.orderDate),
      'status': o.status.label,
      'priority': o.priority.label,
      'notes': o.notes,
      'createdAt': o.createdAt.toIso8601String(),
      'consultantId': o.consultantId,
      'consultationDate':
          o.consultationDate == null ? null : dateOnly(o.consultationDate!),
      'prescription':
          o.prescription == null ? null : prescriptionToApi(o.prescription!),
      'orderPrefix': o.orderPrefix,
      'orderSeq': o.orderSeq,
      'orderNumber': o.orderNumber,
      'discount': o.discount,
      'advance': o.advance,
      'paymentMethod': o.paymentMethod?.label,
    };

OrderDraft orderDraftFromApi(Map<String, dynamic> json) => OrderDraft(
      customerId: requiredString(json, 'customerId'),
      orderDate: requiredDate(json, 'orderDate'),
      orderPrefix: json['orderPrefix'] == null
          ? 'ABC'
          : requiredString(json, 'orderPrefix'),
      orderSeq: json['orderSeq'] == null
          ? null
          : requiredNum(json, 'orderSeq').toInt(),
      notes: json['notes'] as String?,
      priority: json['priority'] == null
          ? OrderPriority.normal
          : OrderPriority.fromLabel(requiredString(json, 'priority')),
    );

OrderDetailsDraft orderDetailsDraftFromApi(Map<String, dynamic> json) {
  final walkInRaw = json['walkIn'];
  if (walkInRaw is! bool) {
    throw ValidationException('walkIn is required and must be a boolean');
  }
  final presc = json['prescription'];
  if (presc is! Map<String, dynamic>) {
    throw ValidationException('prescription is required');
  }
  return OrderDetailsDraft(
    walkIn: walkInRaw,
    consultantId: json['consultantId'] as String?,
    consultationDate: json['consultationDate'] == null
        ? null
        : requiredDate(json, 'consultationDate'),
    prescription: PrescriptionDraft(
      odSph: requiredNum(presc, 'odSph').toDouble(),
      odCyl: requiredNum(presc, 'odCyl').toDouble(),
      odAxis: requiredNum(presc, 'odAxis').toInt(),
      osSph: requiredNum(presc, 'osSph').toDouble(),
      osCyl: requiredNum(presc, 'osCyl').toDouble(),
      osAxis: requiredNum(presc, 'osAxis').toInt(),
      pd: requiredNum(presc, 'pd').toDouble(),
    ),
  );
}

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
