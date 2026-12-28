import 'package:engine/engine.dart';

import 'order_mappers.dart' show dateOnly;

/// Mapping between Supabase rows (snake_case) and the engine
/// appointment models for the app-side Supabase repository.
///
/// PostgREST returns `date` columns as 'YYYY-MM-DD' strings;
/// [dateOnly] (shared with the order mappers) formats DateTimes back
/// for writes.

Appointment appointmentFromRow(Map<String, dynamic> row) => Appointment(
      id: row['id'] as String,
      date: DateTime.parse(row['appointment_date'] as String),
      timeSlot: row['time_slot'] as String,
      customerId: row['customer_id'] as String,
      consultantId: row['consultant_id'] as String,
      status: AppointmentStatus.fromLabel(row['status'] as String),
      notes: row['notes'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
    );

/// Row for inserting or replacing an appointment. The id, created_at
/// and status are left out: inserts take the DB defaults (status starts
/// as 'scheduled') and updates never touch status — it moves only
/// through [AppointmentRepository.setStatus].
Map<String, dynamic> appointmentDraftToRow(AppointmentDraft d) => {
      'customer_id': d.customerId,
      'consultant_id': d.consultantId,
      'appointment_date': dateOnly(d.date),
      'time_slot': d.timeSlot,
      'notes': d.notes,
    };
