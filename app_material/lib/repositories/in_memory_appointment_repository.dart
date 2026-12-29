import 'package:engine/engine.dart';
import 'package:uuid/uuid.dart';

/// In-memory [AppointmentRepository] — the app-side implementation of
/// the engine's persistence contract for tests and design-time runs
/// (no Supabase config). Seeded with mock data. Enforces the engine's
/// cross-record double-booking rule on every create/update, like the
/// Supabase implementation does.
class InMemoryAppointmentRepository implements AppointmentRepository {
  final List<Appointment> _records;

  InMemoryAppointmentRepository({List<Appointment>? seed})
    : _records = List.of(seed ?? const <Appointment>[]);

  @override
  Future<List<Appointment>> list() async {
    final sorted = List<Appointment>.of(_records)
      ..sort((a, b) {
        final byDate = a.date.compareTo(b.date);
        return byDate != 0 ? byDate : a.createdAt.compareTo(b.createdAt);
      });
    return List.unmodifiable(sorted);
  }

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
    final index = _records.indexWhere((a) => a.id == id);
    if (index == -1) {
      throw NotFoundException('Appointment not found: $id');
    }
    draft.validate();
    requireNoDoubleBooking(_records, draft, excludeId: id);
    final existing = _records[index];
    final updated = Appointment(
      id: existing.id,
      date: draft.date,
      timeSlot: draft.timeSlot,
      customerId: draft.customerId,
      consultantId: draft.consultantId,
      status: existing.status,
      notes: draft.notes,
      createdAt: existing.createdAt,
    );
    _records[index] = updated;
    return updated;
  }

  @override
  Future<Appointment> setStatus(
    String id,
    AppointmentStatus status,
  ) async {
    final index = _records.indexWhere((a) => a.id == id);
    if (index == -1) {
      throw NotFoundException('Appointment not found: $id');
    }
    final existing = _records[index];
    requireLegalTransition(existing.status, status);
    final updated = Appointment(
      id: existing.id,
      date: existing.date,
      timeSlot: existing.timeSlot,
      customerId: existing.customerId,
      consultantId: existing.consultantId,
      status: status,
      notes: existing.notes,
      createdAt: existing.createdAt,
    );
    _records[index] = updated;
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    final index = _records.indexWhere((a) => a.id == id);
    if (index == -1) {
      throw NotFoundException('Appointment not found: $id');
    }
    _records.removeAt(index);
  }
}
