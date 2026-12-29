import 'package:engine/engine.dart';
import 'package:supabase/supabase.dart';

import 'dropdown_membership.dart';
import 'postgrest_errors.dart';
import 'supabase_mappers.dart';

/// Supabase-backed [AppointmentRepository] for the Flutter app.
///
/// The app talks to Supabase directly with the publishable key — it
/// never calls the server HTTP API (project AGENTS.md). Table:
/// public.appointments (anon access opened by migration
/// 20261229010000_create_appointments.sql). The engine's
/// double-booking rule and dropdown membership (time slot, when one
/// is provided) are enforced here on every write, like the other
/// app-side repositories.
class SupabaseAppointmentRepository implements AppointmentRepository {
  static const _table = 'appointments';

  final SupabaseClient _client;
  final DropdownOptionRepository _dropdowns;

  SupabaseAppointmentRepository(this._client, this._dropdowns);

  @override
  Future<List<Appointment>> list() async {
    try {
      final rows = await _client
          .from(_table)
          .select()
          .order('appointment_date')
          .order('created_at');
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

  /// Validates the draft, enforces slot membership (when a slot is
  /// provided) and the engine's double-booking rule against the
  /// currently stored records.
  Future<void> _validateWrite(AppointmentDraft draft, {String? excludeId}) async {
    draft.validate();
    final slot = draft.timeSlot;
    if (slot != null) {
      await requireMembers(_dropdowns, {'appointment_time_slot': slot});
    }
    requireNoDoubleBooking(await list(), draft, excludeId: excludeId);
  }

  @override
  Future<Appointment> create(AppointmentDraft draft) async {
    await _validateWrite(draft);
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
    await _validateWrite(draft, excludeId: id);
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
  Future<Appointment> setStatus(
    String id,
    AppointmentStatus status,
  ) async {
    final existing = await getById(id);
    if (existing == null) {
      throw NotFoundException('Appointment not found: $id');
    }
    requireLegalTransition(existing.status, status);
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
}
