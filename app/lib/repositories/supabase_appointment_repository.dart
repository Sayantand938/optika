import 'package:engine/engine.dart';
import 'package:supabase/supabase.dart';

import 'appointment_mappers.dart';
import 'dropdown_membership.dart';
import 'order_mappers.dart' show dateOnly;
import 'postgrest_errors.dart';

/// Supabase-backed [AppointmentRepository] for the Flutter app.
///
/// The app talks to Supabase directly with the publishable key — it
/// never calls the server HTTP API (project AGENTS.md). Table:
/// public.appointments (migration
/// 20261229010000_create_appointments.sql, anon access opened by its
/// RLS policy).
class SupabaseAppointmentRepository implements AppointmentRepository {
  static const _table = 'appointments';

  final SupabaseClient _client;
  final DropdownOptionRepository _dropdowns;

  SupabaseAppointmentRepository(this._client, this._dropdowns);

  @override
  Future<List<Appointment>> list() async {
    try {
      // ascending is explicit: postgrest-dart defaults to DESC.
      final rows = await _client
          .from(_table)
          .select()
          .order('appointment_date', ascending: true);
      return rows.map(appointmentFromRow).toList();
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }

  @override
  Future<Appointment?> getById(String id) async {
    try {
      final row = await _client
          .from(_table)
          .select()
          .eq('id', id)
          .maybeSingle();
      if (row == null) return null;
      return appointmentFromRow(row);
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }

  @override
  Future<Appointment> create(AppointmentDraft draft) async {
    draft.validate();
    await requireMembers(_dropdowns, {
      'appointment_time_slot': draft.timeSlot,
    });
    await _requireNoDoubleBooking(draft);
    try {
      final row = await _client
          .from(_table)
          .insert(appointmentDraftToRow(draft))
          .select()
          .single();
      return appointmentFromRow(row);
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }

  @override
  Future<Appointment> update(String id, AppointmentDraft draft) async {
    draft.validate();
    await requireMembers(_dropdowns, {
      'appointment_time_slot': draft.timeSlot,
    });
    final current = await getById(id);
    if (current == null) {
      throw NotFoundException('Appointment not found: $id');
    }
    // Only a scheduled record can double-book after the update —
    // terminal records keep their status and free their slot.
    if (current.status == AppointmentStatus.scheduled) {
      await _requireNoDoubleBooking(draft, excludeId: id);
    }
    try {
      final row = await _client
          .from(_table)
          .update(appointmentDraftToRow(draft))
          .eq('id', id)
          .select()
          .maybeSingle();
      if (row == null) {
        throw NotFoundException('Appointment not found: $id');
      }
      return appointmentFromRow(row);
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }

  @override
  Future<Appointment> setStatus(String id, AppointmentStatus status) async {
    final current = await getById(id);
    if (current == null) {
      throw NotFoundException('Appointment not found: $id');
    }
    // Engine rule: only a scheduled appointment moves, and only to
    // cancelled or completed (docs/features/appointments.md).
    requireLegalTransition(current.status, status);
    try {
      final row = await _client
          .from(_table)
          .update({'status': status.label})
          .eq('id', id)
          .select()
          .maybeSingle();
      if (row == null) {
        throw NotFoundException('Appointment not found: $id');
      }
      return appointmentFromRow(row);
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      final row = await _client
          .from(_table)
          .delete()
          .eq('id', id)
          .select()
          .maybeSingle();
      if (row == null) {
        throw NotFoundException('Appointment not found: $id');
      }
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }

  /// Loads the consultant's scheduled appointments on the draft's date
  /// and applies the engine double-booking rule — the query narrows the
  /// candidates, the engine rule ([requireNoDoubleBooking]) makes the
  /// final call and owns the error message. App-layer enforcement,
  /// same pattern as dropdown membership (docs/features/
  /// appointments.md); the small-shop write volume makes the
  /// check-then-write race acceptable.
  Future<void> _requireNoDoubleBooking(
    AppointmentDraft draft, {
    String? excludeId,
  }) async {
    try {
      final rows = await _client
          .from(_table)
          .select()
          .eq('consultant_id', draft.consultantId)
          .eq('appointment_date', dateOnly(draft.date))
          .eq('status', AppointmentStatus.scheduled.label);
      final candidates = rows.map(appointmentFromRow).toList();
      requireNoDoubleBooking(candidates, draft, excludeId: excludeId);
    } on PostgrestException catch (e) {
      rethrowAsValidation(e);
    }
  }
}
