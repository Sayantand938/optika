import 'package:engine/engine.dart';
import 'package:uuid/uuid.dart';

/// In-memory [AppointmentRepository] — the app-side implementation of
/// the engine's persistence contract, seeded with design-time mock
/// data (tests, design-time runs without Supabase config).
class InMemoryAppointmentRepository implements AppointmentRepository {
  final List<Appointment> _records;

  InMemoryAppointmentRepository({List<Appointment>? seed})
      : _records = List.of(seed ?? const <Appointment>[]);

  @override
  Future<List<Appointment>> list() async => List.unmodifiable(_records);

  @override
  Future<Appointment?> getById(String id) async {
    for (final a in _records) {
      if (a.id == id) return a;
    }
    return null;
  }

  @override
  Future<Appointment> create(AppointmentDraft draft) async {
    draft.validate();
    requireNoDoubleBooking(_records, draft);
    final appointment = Appointment(
      id: const Uuid().v4(),
      date: draft.date,
      timeSlot: draft.timeSlot,
      customerId: draft.customerId,
      consultantId: draft.consultantId,
      notes: draft.notes,
      createdAt: DateTime.now(),
    );
    _records.add(appointment);
    return appointment;
  }

  @override
  Future<Appointment> update(String id, AppointmentDraft draft) async {
    draft.validate();
    final index = _records.indexWhere((a) => a.id == id);
    if (index == -1) throw NotFoundException('Appointment not found: $id');
    final current = _records[index];
    // Only a scheduled record can double-book after the update —
    // terminal records keep their status and free their slot.
    if (current.status == AppointmentStatus.scheduled) {
      requireNoDoubleBooking(_records, draft, excludeId: id);
    }
    final updated = Appointment(
      id: id,
      date: draft.date,
      timeSlot: draft.timeSlot,
      customerId: draft.customerId,
      consultantId: draft.consultantId,
      // Status is untouched by update — it moves only via setStatus.
      status: current.status,
      notes: draft.notes,
      createdAt: current.createdAt,
    );
    _records[index] = updated;
    return updated;
  }

  @override
  Future<Appointment> setStatus(String id, AppointmentStatus status) async {
    final index = _records.indexWhere((a) => a.id == id);
    if (index == -1) throw NotFoundException('Appointment not found: $id');
    final current = _records[index];
    requireLegalTransition(current.status, status);
    final updated = Appointment(
      id: current.id,
      date: current.date,
      timeSlot: current.timeSlot,
      customerId: current.customerId,
      consultantId: current.consultantId,
      status: status,
      notes: current.notes,
      createdAt: current.createdAt,
    );
    _records[index] = updated;
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    final index = _records.indexWhere((a) => a.id == id);
    if (index == -1) throw NotFoundException('Appointment not found: $id');
    _records.removeAt(index);
  }
}
