import 'package:engine/engine.dart';

/// Design-time seed data for the in-memory AppointmentRepository.
/// References the mock customers (c1..c6) and consultants (dr1..dr5)
/// by id, exactly like production rows reference real records.
final mockAppointments = <Appointment>[
  Appointment(
    id: 'a1',
    date: DateTime(2026, 12, 29),
    timeSlot: '10:00 AM',
    customerId: 'c1',
    consultantId: 'dr1',
    notes: 'First visit — full eye checkup',
    createdAt: DateTime(2026, 12, 28, 9, 30),
  ),
  Appointment(
    id: 'a2',
    date: DateTime(2026, 12, 29),
    timeSlot: '12:00 PM',
    customerId: 'c2',
    consultantId: 'dr2',
    createdAt: DateTime(2026, 12, 28, 10, 5),
  ),
  Appointment(
    id: 'a3',
    date: DateTime(2026, 12, 30),
    timeSlot: '04:00 PM',
    customerId: 'c3',
    consultantId: 'dr1',
    status: AppointmentStatus.completed,
    notes: 'Follow-up — prescription renewal',
    createdAt: DateTime(2026, 12, 27, 14, 20),
  ),
  Appointment(
    id: 'a4',
    date: DateTime(2026, 12, 31),
    timeSlot: '11:00 AM',
    customerId: 'c4',
    consultantId: 'dr3',
    status: AppointmentStatus.cancelled,
    createdAt: DateTime(2026, 12, 28, 8, 15),
  ),
  Appointment(
    id: 'a5',
    date: DateTime(2027, 1, 2),
    timeSlot: '09:00 AM',
    customerId: 'c5',
    consultantId: 'dr4',
    notes: 'Prefers morning slots',
    createdAt: DateTime(2026, 12, 28, 11, 0),
  ),
];
