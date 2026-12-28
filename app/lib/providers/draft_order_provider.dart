import 'dart:developer' as developer;

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'order_wizard_provider.dart';
import 'orders_provider.dart';

/// The wizard's draft order fetched fresh from the repository — steps
/// 4-5 read the authoritative record (billing amounts, status) from
/// here rather than from local form state, like the React
/// `useOrderStore.order` (which the server returns fully populated).
/// Also owns the step-5 confirm action (the React store's
/// confirmOrder), kept out of order_wizard_provider.dart for Rule 3.
class DraftOrderState {
  final Order? order;
  final bool loading;
  final bool confirming;

  /// Clean user-facing message (Rule 6); full errors are logged.
  final String? error;

  const DraftOrderState({
    this.order,
    this.loading = false,
    this.confirming = false,
    this.error,
  });

  static const _unset = Object();

  DraftOrderState copyWith({
    Object? order = _unset,
    bool? loading,
    bool? confirming,
    Object? error = _unset,
  }) {
    return DraftOrderState(
      order: order == _unset ? this.order : order as Order?,
      loading: loading ?? this.loading,
      confirming: confirming ?? this.confirming,
      error: error == _unset ? this.error : error as String?,
    );
  }
}

class DraftOrderNotifier extends Notifier<DraftOrderState> {
  @override
  DraftOrderState build() => const DraftOrderState();

  OrderRepository get _repo => ref.read(orderRepositoryProvider);

  String? get _draftId => ref.read(orderWizardProvider).draftId;

  /// Loads the draft's current record (called when step 4 or 5 opens).
  /// Without a draft it is a no-op, like the items loader.
  Future<void> load() async {
    final draftId = _draftId;
    if (draftId == null) return;
    state = state.copyWith(loading: true, error: null);
    try {
      final order = await _repo.getById(draftId);
      state = state.copyWith(order: order, loading: false);
    } catch (e, st) {
      developer.log('order wizard load draft failed', error: e, stackTrace: st);
      state = state.copyWith(loading: false, error: 'Failed to load the order');
    }
  }

  /// Replaces the cached record with an order returned by a mutation
  /// (e.g. the billing save) so readers never see stale amounts —
  /// the React store's setOrder(updated).
  void applyOrder(Order order) => state = state.copyWith(order: order);

  /// Step 5 confirm — port of the React confirmOrder: draft →
  /// confirmed is permanent. On success the confirmed record replaces
  /// the state (the summary screen switches to its success view) and
  /// the orders list is invalidated so it reloads when the wizard
  /// closes.
  Future<void> confirmOrder() async {
    if (state.confirming) return;
    final draftId = _draftId;
    if (draftId == null) {
      state = state.copyWith(
        error: 'No draft order — please complete the earlier steps',
      );
      return;
    }
    state = state.copyWith(confirming: true, error: null);
    try {
      final confirmed = await _repo.confirm(draftId);
      ref.invalidate(ordersProvider);
      state = state.copyWith(order: confirmed, confirming: false);
    } on ValidationException catch (e, st) {
      developer.log(
        'order wizard confirmOrder validation failed',
        error: e,
        stackTrace: st,
      );
      state = state.copyWith(confirming: false, error: e.message);
    } catch (e, st) {
      developer.log(
        'order wizard confirmOrder failed',
        error: e,
        stackTrace: st,
      );
      state = state.copyWith(
        confirming: false,
        error: 'Failed to confirm the order',
      );
    }
  }

  /// Fresh state (called when the shell opens the wizard).
  void reset() => state = const DraftOrderState();
}

final draftOrderProvider =
    NotifierProvider<DraftOrderNotifier, DraftOrderState>(
      DraftOrderNotifier.new,
    );
