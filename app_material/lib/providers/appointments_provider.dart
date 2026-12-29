import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_appointments.dart';
import '../repositories/in_memory_appointment_repository.dart';
import '../repositories/supabase_appointment_repository.dart';
import 'async_value_x.dart';
import 'dropdown_options_provider.dart';
import 'supabase_client_provider.dart';

/// The app-side persistence implementation behind the engine's
/// [AppointmentRepository] contract. With Supabase config injected at
/// build/run time (--dart-define) it talks to Supabase directly with
/// the publishable key; without config it falls back to the in-memory
/// implementation seeded with mock data (tests, design-time runs).
final appointmentRepositoryProvider = Provider<AppointmentRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client != null) {
    return SupabaseAppointmentRepository(
      client,
      ref.watch(dropdownOptionRepositoryProvider),
    );
  }
  return InMemoryAppointmentRepository(seed: mockAppointments);
});

/// Shared appointment state, loaded and mutated through the engine's
/// [AppointmentRepository] contract (async). Mutations validate through
/// the engine draft and surface ValidationException/NotFoundException.
class AppointmentsNotifier extends AsyncNotifier<List<Appointment>> {
  @override
  Future<List<Appointment>> build() =>
      ref.watch(appointmentRepositoryProvider).list();

  List<Appointment> get _current => state.dataOrEmpty;

  Future<Appointment> add(AppointmentDraft draft) async {
    final created =
        await ref.read(appointmentRepositoryProvider).create(draft);
    state = AsyncData([..._current, created]);
    return created;
  }

  Future<Appointment> replace(String id, AppointmentDraft draft) async {
    final updated =
        await ref.read(appointmentRepositoryProvider).update(id, draft);
    state = AsyncData([
      for (final a in _current)
        if (a.id == id) updated else a,
    ]);
    return updated;
  }

  Future<Appointment> setStatus(
    String id,
    AppointmentStatus status,
  ) async {
    final updated = await ref
        .read(appointmentRepositoryProvider)
        .setStatus(id, status);
    state = AsyncData([
      for (final a in _current)
        if (a.id == id) updated else a,
    ]);
    return updated;
  }

  Future<void> remove(String id) async {
    await ref.read(appointmentRepositoryProvider).delete(id);
    state = AsyncData(_current.where((a) => a.id != id).toList());
  }
}

final appointmentsProvider =
    AsyncNotifierProvider<AppointmentsNotifier, List<Appointment>>(
      AppointmentsNotifier.new,
    );

/// Looks up a single appointment by id; null while loading or missing.
final appointmentByIdProvider = Provider.family<Appointment?, String>((ref, id) {
  final appointments = ref.watch(appointmentsProvider).dataOrEmpty;
  for (final a in appointments) {
    if (a.id == id) return a;
  }
  return null;
});
