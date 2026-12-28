import 'dart:developer' as developer;

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'order_wizard_provider.dart';
import 'orders_provider.dart';

/// State for wizard step 3 (order item lines) — port of
/// web/src/stores/useOrderItemsStore.ts. Lines persist immediately as
/// they are added/changed — Next just advances. Split into its own
/// provider file exactly like the React store split (Rule 3).
class OrderItemsState {
  final List<OrderItem> items;
  final bool loading;
  final bool submitting;

  /// Clean user-facing message (Rule 6); full errors are logged.
  final String? error;

  const OrderItemsState({
    this.items = const [],
    this.loading = false,
    this.submitting = false,
    this.error,
  });

  static const _unset = Object();

  OrderItemsState copyWith({
    List<OrderItem>? items,
    bool? loading,
    bool? submitting,
    Object? error = _unset,
  }) {
    return OrderItemsState(
      items: items ?? this.items,
      loading: loading ?? this.loading,
      submitting: submitting ?? this.submitting,
      error: error == _unset ? this.error : error as String?,
    );
  }
}

class OrderItemsNotifier extends Notifier<OrderItemsState> {
  @override
  OrderItemsState build() => const OrderItemsState();

  OrderRepository get _repo => ref.read(orderRepositoryProvider);

  String? get _draftId => ref.read(orderWizardProvider).draftId;

  /// Loads the draft's current lines (called when step 3 opens).
  Future<void> loadItems() async {
    final draftId = _draftId;
    if (draftId == null) return;
    state = state.copyWith(loading: true, error: null);
    try {
      final items = await _repo.listItems(draftId);
      state = state.copyWith(items: items, loading: false);
    } catch (e, st) {
      developer.log('order wizard loadItems failed', error: e, stackTrace: st);
      state = state.copyWith(
        loading: false,
        error: 'Failed to load the order lines',
      );
    }
  }

  /// Adds a line — port of the React addItem. The unit price comes
  /// from the selected catalogue product (the app talks to Supabase
  /// directly; there is no server to derive it).
  Future<void> addItem(
    OrderItemType type,
    String productId,
    int quantity,
    double unitPrice,
  ) async {
    final draftId = _draftId;
    if (draftId == null) {
      state = state.copyWith(
        error: 'No draft order — please complete the earlier steps',
      );
      return;
    }
    state = state.copyWith(submitting: true, error: null);
    try {
      await _repo.addItem(
        draftId,
        OrderItemDraft(
          productType: type,
          productId: productId,
          quantity: quantity,
        ),
        unitPrice,
      );
      await _reload(draftId);
      ref.invalidate(ordersProvider);
      state = state.copyWith(submitting: false);
    } on ValidationException catch (e, st) {
      developer.log(
        'order wizard addItem validation failed',
        error: e,
        stackTrace: st,
      );
      state = state.copyWith(submitting: false, error: e.message);
    } catch (e, st) {
      developer.log('order wizard addItem failed', error: e, stackTrace: st);
      state = state.copyWith(
        submitting: false,
        error: 'Failed to add the item',
      );
    }
  }

  /// Sets a line's quantity (absolute, ≥ 1) — port of setQuantity.
  Future<void> setQuantity(String itemId, int quantity) async {
    final draftId = _draftId;
    if (draftId == null) {
      state = state.copyWith(
        error: 'No draft order — please complete the earlier steps',
      );
      return;
    }
    state = state.copyWith(submitting: true, error: null);
    try {
      await _repo.setItemQuantity(draftId, itemId, quantity);
      await _reload(draftId);
      ref.invalidate(ordersProvider);
      state = state.copyWith(submitting: false);
    } on ValidationException catch (e, st) {
      developer.log(
        'order wizard setQuantity validation failed',
        error: e,
        stackTrace: st,
      );
      state = state.copyWith(submitting: false, error: e.message);
    } catch (e, st) {
      developer.log(
        'order wizard setQuantity failed',
        error: e,
        stackTrace: st,
      );
      state = state.copyWith(
        submitting: false,
        error: 'Failed to update the quantity',
      );
    }
  }

  /// Removes a line — port of removeItem.
  Future<void> removeItem(String itemId) async {
    final draftId = _draftId;
    if (draftId == null) {
      state = state.copyWith(
        error: 'No draft order — please complete the earlier steps',
      );
      return;
    }
    state = state.copyWith(submitting: true, error: null);
    try {
      await _repo.removeItem(draftId, itemId);
      await _reload(draftId);
      ref.invalidate(ordersProvider);
      state = state.copyWith(submitting: false);
    } on ValidationException catch (e, st) {
      developer.log(
        'order wizard removeItem validation failed',
        error: e,
        stackTrace: st,
      );
      state = state.copyWith(submitting: false, error: e.message);
    } catch (e, st) {
      developer.log('order wizard removeItem failed', error: e, stackTrace: st);
      state = state.copyWith(
        submitting: false,
        error: 'Failed to remove the item',
      );
    }
  }

  /// Reloads the lines after a mutation. Handles its own errors so a
  /// reload failure is never misreported as a mutation failure (the
  /// line WAS persisted) — it surfaces as a refresh error instead.
  Future<void> _reload(String draftId) async {
    try {
      final items = await _repo.listItems(draftId);
      state = state.copyWith(items: items);
    } catch (e, st) {
      developer.log(
        'order wizard reload items failed',
        error: e,
        stackTrace: st,
      );
      state = state.copyWith(error: 'Failed to refresh the order lines');
    }
  }

  /// Fresh step-3 state (called when the shell opens the wizard).
  void reset() => state = const OrderItemsState();
}

final orderItemsProvider =
    NotifierProvider<OrderItemsNotifier, OrderItemsState>(
      OrderItemsNotifier.new,
    );
