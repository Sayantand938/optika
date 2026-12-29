import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_customers.dart';
import '../repositories/in_memory_customer_repository.dart';
import '../repositories/supabase_customer_repository.dart';
import 'async_value_x.dart';
import 'dropdown_options_provider.dart';
import 'supabase_client_provider.dart';

/// The app-side persistence implementation behind the engine's
/// [CustomerRepository] contract. The Flutter app imports the engine
/// directly and talks to Supabase itself — it never calls the server
/// HTTP API (project AGENTS.md). When no Supabase config is provided
/// at build time (--dart-define), falls back to the in-memory
/// implementation seeded with mock data (tests, design-time runs).
final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client != null) {
    return SupabaseCustomerRepository(
      client,
      ref.watch(dropdownOptionRepositoryProvider),
    );
  }
  return InMemoryCustomerRepository(seed: mockCustomers);
});

/// Shared customer state, loaded and mutated through the engine's
/// [CustomerRepository] contract (async). Mutations validate through
/// the engine draft and surface ValidationException/NotFoundException.
class CustomersNotifier extends AsyncNotifier<List<Customer>> {
  @override
  Future<List<Customer>> build() =>
      ref.watch(customerRepositoryProvider).list();

  List<Customer> get _current => state.dataOrEmpty;

  /// Returns the created customer so callers (e.g. the order wizard's
  /// inline add-customer flow) can prefill it on return.
  Future<Customer> add(CustomerDraft draft) async {
    final created = await ref.read(customerRepositoryProvider).create(draft);
    state = AsyncData([..._current, created]);
    return created;
  }

  Future<Customer> replace(String id, CustomerDraft draft) async {
    final updated = await ref
        .read(customerRepositoryProvider)
        .update(id, draft);
    state = AsyncData([
      for (final c in _current)
        if (c.id == id) updated else c,
    ]);
    return updated;
  }

  Future<void> remove(String id) async {
    await ref.read(customerRepositoryProvider).delete(id);
    state = AsyncData(_current.where((c) => c.id != id).toList());
  }
}

final customersProvider =
    AsyncNotifierProvider<CustomersNotifier, List<Customer>>(
      CustomersNotifier.new,
    );

/// Looks up a single customer by id; null while loading or when missing.
final customerByIdProvider = Provider.family<Customer?, String>((ref, id) {
  final customers = ref.watch(customersProvider).dataOrEmpty;
  for (final c in customers) {
    if (c.id == id) return c;
  }
  return null;
});
