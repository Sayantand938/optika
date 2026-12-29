import 'package:engine/engine.dart';

/// Design-time appointment seed data — mirrors the appointments in
/// supabase/seed.sql. No time slots yet (owner decision: the first
/// version books date + customer + consultant only; slots return in a
/// later leg). Ids reference the mock customers (c1..c6) and
/// consultants (dr1..dr5).
final mockAppointments = <Appointment>[
  Appointment(
    id: 'a1',
    date: DateTime(2026, 12, 30),
    customerId: 'c1',
    consultantId: 'dr1',
    createdAt: DateTime(2026, 12, 29, 9),
  ),
  Appointment(
    id: 'a2',
    date: DateTime(2026, 12, 30),
    customerId: 'c2',
    consultantId: 'dr2',
    createdAt: DateTime(2026, 12, 29, 10),
  ),
  Appointment(
    id: 'a3',
    date: DateTime(2026, 12, 31),
    customerId: 'c3',
    consultantId: 'dr1',
    status: AppointmentStatus.completed,
    notes: 'Regular checkup',
    createdAt: DateTime(2026, 12, 28, 15),
  ),
  Appointment(
    id: 'a4',
    date: DateTime(2026, 12, 29),
    customerId: 'c4',
    consultantId: 'dr3',
    status: AppointmentStatus.cancelled,
    createdAt: DateTime(2026, 12, 27, 11),
  ),
];
