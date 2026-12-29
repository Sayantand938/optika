import 'dart:developer' as developer;

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'order_wizard_provider.dart';
import 'orders_provider.dart';

/// State for wizard step 4 (billing) — raw form strings, parsed at
/// submit; the engine's [OrderBillingDraft.validate] enforces the
/// business rules (Rule 6: engine throws, the UI shows the message).
class OrderBillingState {
  final String discount;
  final String advance;
  final String paymentMethod;
  final bool submitting;

  /// Clean user-facing message (Rule 6); full errors are logged.
  final String? error;

  const OrderBillingState({
    this.discount = '',
    this.advance = '',
    this.paymentMethod = 'cash',
    this.submitting = false,
    this.error,
  });

  static const _unset = Object();

  OrderBillingState copyWith({
    String? discount,
    String? advance,
    String? paymentMethod,
    bool? submitting,
    Object? error = _unset,
  }) {
    return OrderBillingState(
      discount: discount ?? this.discount,
      advance: advance ?? this.advance,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      submitting: submitting ?? this.submitting,
      error: error == _unset ? this.error : error as String?,
    );
  }
}

/// Compact amount text for form prefill: whole rupees without
/// decimals, fractions with two.
String amountText(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

class OrderBillingNotifier extends Notifier<OrderBillingState> {
  @override
  OrderBillingState build() => const OrderBillingState();

  OrderRepository get _repo => ref.read(orderRepositoryProvider);

  String? get _draftId => ref.read(orderWizardProvider).draftId;

  void setDiscount(String value) =>
      state = state.copyWith(discount: value, error: null);

  void setAdvance(String value) =>
      state = state.copyWith(advance: value, error: null);

  void setPaymentMethod(String value) =>
      state = state.copyWith(paymentMethod: value, error: null);

  /// Parses an optional amount field: blank means 0, junk or
  /// non-finite values are rejected with a clean message.
  static double? _parseAmount(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 0.0;
    final value = double.tryParse(trimmed);
    // isFinite is false for NaN and Infinity — both would otherwise
    // sail through the engine's comparisons.
    if (value == null || !value.isFinite) return null;
    return value;
  }

  /// Step 4 submit — applies the billing through the repository (the
  /// engine validates discount/advance against the order's items
  /// total), refreshes the orders list, and advances to step 5.
  Future<void> submitStepFour() async {
    if (state.submitting) return;
    final draftId = _draftId;
    if (draftId == null) {
      state = state.copyWith(
        error: 'No draft order — please complete step 1 first',
      );
      return;
    }
    final discount = _parseAmount(state.discount);
    final advance = _parseAmount(state.advance);
    if (discount == null || advance == null) {
      state = state.copyWith(
        error: 'Discount and advance must be valid amounts',
      );
      return;
    }
    state = state.copyWith(submitting: true, error: null);
    try {
      await _repo.updateBilling(
        draftId,
        OrderBillingDraft(
          discount: discount,
          advance: advance,
          paymentMethod: state.paymentMethod,
        ),
      );
      // Force the orders list to reload when the wizard closes.
      ref.invalidate(ordersProvider);
      ref.read(orderWizardProvider.notifier).goToStep(5);
      state = state.copyWith(submitting: false);
    } on ValidationException catch (e, st) {
      developer.log(
        'order wizard submitStepFour validation failed',
        error: e,
        stackTrace: st,
      );
      state = state.copyWith(submitting: false, error: e.message);
    } catch (e, st) {
      developer.log(
        'order wizard submitStepFour failed',
        error: e,
        stackTrace: st,
      );
      state = state.copyWith(
        submitting: false,
        error: 'Failed to save the billing details',
      );
    }
  }

  /// Step 5 save — confirms the draft (draft → confirmed) through the
  /// repository and refreshes the orders list. Returns true on
  /// success; the caller pops the wizard and resets the providers.
  Future<bool> confirmOrder() async {
    if (state.submitting) return false;
    final draftId = _draftId;
    if (draftId == null) {
      state = state.copyWith(
        error: 'No draft order — please complete step 1 first',
      );
      return false;
    }
    state = state.copyWith(submitting: true, error: null);
    try {
      await _repo.confirm(draftId);
      ref.invalidate(ordersProvider);
      state = state.copyWith(submitting: false);
      return true;
    } on ValidationException catch (e, st) {
      developer.log(
        'order wizard confirmOrder refused',
        error: e,
        stackTrace: st,
      );
      state = state.copyWith(submitting: false, error: e.message);
      return false;
    } catch (e, st) {
      developer.log(
        'order wizard confirmOrder failed',
        error: e,
        stackTrace: st,
      );
      state = state.copyWith(
        submitting: false,
        error: 'Failed to save the order',
      );
      return false;
    }
  }

  /// Prefills step-4 state from an existing order (edit mode).
  void loadFromOrder(Order order) {
    state = OrderBillingState(
      discount: order.discount == 0 ? '' : amountText(order.discount),
      advance: order.advance == 0 ? '' : amountText(order.advance),
      paymentMethod: order.paymentMethod ?? 'cash',
    );
  }

  /// Fresh step-4 state (called when the orders FAB opens the wizard
  /// and after a successful save).
  void reset() => state = const OrderBillingState();
}

final orderBillingProvider =
    NotifierProvider<OrderBillingNotifier, OrderBillingState>(
      OrderBillingNotifier.new,
    );
