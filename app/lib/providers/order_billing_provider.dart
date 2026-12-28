import 'dart:developer' as developer;

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'draft_order_provider.dart';
import 'order_wizard_provider.dart';
import 'orders_provider.dart';

/// State for wizard step 4 (billing) — port of
/// web/src/stores/useOrderBillingStore.ts. The order total is never
/// typed here: it is computed from the item lines (engine
/// [orderItemsTotal]); discount, advance and payment method are the
/// editable values and the balance due is derived (engine
/// [orderBalanceDue]). Split into its own provider file exactly like
/// the React store split (Rule 3).
class OrderBillingState {
  /// Raw text input, exactly like the React store's string state.
  final String discount;
  final String advance;

  /// '' = nothing chosen yet (the React `PaymentMethod | ''`).
  final String paymentMethod;
  final bool submitting;

  /// Clean user-facing message (Rule 6); full errors are logged.
  final String? error;

  const OrderBillingState({
    this.discount = '',
    this.advance = '',
    this.paymentMethod = '',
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

/// Display labels for payment methods — port of `METHOD_LABELS` in
/// web/src/components/OrderStepBilling.tsx. Unknown (managed dropdown)
/// labels render raw, exactly like React's `METHOD_LABELS[m] ?? m`.
const paymentMethodDisplayLabels = <String, String>{
  'cash': 'Cash',
  'upi': 'UPI',
  'card': 'Card',
};

String paymentMethodDisplayLabel(String label) =>
    paymentMethodDisplayLabels[label] ?? label;

class OrderBillingNotifier extends Notifier<OrderBillingState> {
  @override
  OrderBillingState build() => const OrderBillingState();

  OrderRepository get _repo => ref.read(orderRepositoryProvider);

  String? get _draftId => ref.read(orderWizardProvider).draftId;

  void setDiscount(String value) =>
      state = state.copyWith(discount: value, error: null);

  void setAdvance(String value) =>
      state = state.copyWith(advance: value, error: null);

  void setPaymentMethod(String method) =>
      state = state.copyWith(paymentMethod: method, error: null);

  /// Prefills the form from an already-saved billing (re-entering
  /// step 4) — port of the React prefillFromOrder. Zero amounts stay
  /// blank, exactly like the React `order.discount ? String(...) : ''`.
  void prefillFromOrder(Order order) {
    state = state.copyWith(
      discount: order.discount == 0 ? '' : _formatAmount(order.discount),
      advance: order.advance == 0 ? '' : _formatAmount(order.advance),
      paymentMethod: order.paymentMethod ?? '',
      error: null,
    );
  }

  /// Formats a stored amount for the raw-input fields the way React's
  /// String(number) does (2.0 → '2', 2.5 → '2.5').
  static String _formatAmount(double value) => value == value.truncateToDouble()
      ? value.toInt().toString()
      : value.toString();

  /// Step 4 submit — port of the React submitBilling, including its
  /// client-side validations and messages. Saves through the
  /// repository and advances to step 5.
  Future<void> submitBilling() async {
    if (state.submitting) return;
    final draftId = _draftId;
    if (draftId == null) {
      state = state.copyWith(
        error: 'No draft order — please complete the earlier steps',
      );
      return;
    }
    final paymentMethod = state.paymentMethod;
    if (paymentMethod.isEmpty) {
      state = state.copyWith(error: 'Please choose a payment method');
      return;
    }
    // React: Number('') is 0 but the store trim-checks first; a
    // non-numeric input is NaN and rejected via Number.isNaN.
    // double.tryParse matches for every realistic input (it also
    // tolerates surrounding whitespace like Number does) — except
    // that it PARSES 'NaN' to double.nan, which React's Number()
    // also produces and then rejects, so the isNaN guards below are
    // load-bearing (NaN comparisons are all false and would
    // otherwise sail through this check and the engine's).
    final discountNum = _parseAmount(state.discount);
    if (discountNum == null || discountNum.isNaN || discountNum < 0) {
      state = state.copyWith(error: 'Discount must be a non-negative number');
      return;
    }
    final advanceNum = _parseAmount(state.advance);
    if (advanceNum == null || advanceNum.isNaN || advanceNum < 0) {
      state = state.copyWith(error: 'Advance must be a non-negative number');
      return;
    }
    state = state.copyWith(submitting: true, error: null);
    try {
      final updated = await _repo.updateBilling(
        draftId,
        OrderBillingDraft(
          discount: discountNum,
          advance: advanceNum,
          paymentMethod: paymentMethod,
        ),
      );
      // Keep the cached draft record fresh like the React store's
      // setOrder(updated) — readers between this submit and the
      // step-5 reload must not see the pre-billing amounts.
      ref.read(draftOrderProvider.notifier).applyOrder(updated);
      // Force the orders list to reload when the wizard closes.
      ref.invalidate(ordersProvider);
      ref.read(orderWizardProvider.notifier).goToStep(5);
      state = state.copyWith(submitting: false);
    } on ValidationException catch (e, st) {
      developer.log(
        'order wizard submitBilling validation failed',
        error: e,
        stackTrace: st,
      );
      state = state.copyWith(submitting: false, error: e.message);
    } catch (e, st) {
      developer.log(
        'order wizard submitBilling failed',
        error: e,
        stackTrace: st,
      );
      state = state.copyWith(
        submitting: false,
        error: 'Failed to save the billing details',
      );
    }
  }

  /// Blank input means 0 (the React `trim() === '' ? 0 : Number(...)`);
  /// anything unparseable means NaN, which the caller rejects.
  static double? _parseAmount(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 0;
    return double.tryParse(trimmed);
  }

  /// Fresh step-4 state (called when the shell opens the wizard).
  void reset() => state = const OrderBillingState();
}

final orderBillingProvider =
    NotifierProvider<OrderBillingNotifier, OrderBillingState>(
      OrderBillingNotifier.new,
    );
