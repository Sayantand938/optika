import 'dart:developer' as developer;

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'orders_provider.dart';

/// State for the new-order wizard — port of the wizard slice of
/// web/src/stores/useOrderStore.ts. Steps are 1-based (1..5); leg 4
/// implements step 1 only, the rest render as "(soon)" placeholders.
class OrderWizardState {
  final int currentStep;
  final String? customerId;
  final DateTime orderDate;
  final String priority;
  final String notes;
  final String orderPrefix;

  /// '' = auto-assign on save (the repository picks the next number).
  final String orderSeq;

  /// Last value auto-filled by [OrderWizardNotifier.loadNextSeq] — the
  /// React `lastAutoSeq` guard: auto-fill only ever replaces the field
  /// when it is empty or still shows the previous auto value, so a
  /// manually typed number is never clobbered.
  final String lastAutoSeq;
  final bool submitting;

  /// Clean user-facing message (Rule 6); full errors are logged.
  final String? error;

  /// Id of the draft created by [OrderWizardNotifier.submitStepOne].
  final String? draftId;

  /// Human-readable number of the draft (e.g. 'ABC-8') — shown on the
  /// step-2 screen like the React 'Draft order …' line.
  final String? draftOrderNumber;

  const OrderWizardState({
    this.currentStep = 1,
    this.customerId,
    required this.orderDate,
    this.priority = 'normal',
    this.notes = '',
    this.orderPrefix = 'ABC',
    this.orderSeq = '',
    this.lastAutoSeq = '',
    this.submitting = false,
    this.error,
    this.draftId,
    this.draftOrderNumber,
  });

  static const _unset = Object();

  OrderWizardState copyWith({
    int? currentStep,
    Object? customerId = _unset,
    DateTime? orderDate,
    String? priority,
    String? notes,
    String? orderPrefix,
    String? orderSeq,
    String? lastAutoSeq,
    bool? submitting,
    Object? error = _unset,
    Object? draftId = _unset,
    Object? draftOrderNumber = _unset,
  }) {
    return OrderWizardState(
      currentStep: currentStep ?? this.currentStep,
      customerId: customerId == _unset
          ? this.customerId
          : customerId as String?,
      orderDate: orderDate ?? this.orderDate,
      priority: priority ?? this.priority,
      notes: notes ?? this.notes,
      orderPrefix: orderPrefix ?? this.orderPrefix,
      orderSeq: orderSeq ?? this.orderSeq,
      lastAutoSeq: lastAutoSeq ?? this.lastAutoSeq,
      submitting: submitting ?? this.submitting,
      error: error == _unset ? this.error : error as String?,
      draftId: draftId == _unset ? this.draftId : draftId as String?,
      draftOrderNumber: draftOrderNumber == _unset
          ? this.draftOrderNumber
          : draftOrderNumber as String?,
    );
  }
}

DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// Display labels for priority values — port of `PRIORITY_LABELS` in
/// web/src/components/OrderStepCustomer.tsx. Unknown (managed dropdown)
/// labels render raw, exactly like React's `PRIORITY_LABELS[p] ?? p`.
const priorityDisplayLabels = <String, String>{
  'normal': 'Normal',
  'urgent': 'Urgent',
};

String priorityDisplayLabel(String label) =>
    priorityDisplayLabels[label] ?? label;

class OrderWizardNotifier extends Notifier<OrderWizardState> {
  @override
  OrderWizardState build() => OrderWizardState(orderDate: _today());

  OrderRepository get _repo => ref.read(orderRepositoryProvider);

  /// Prefix used for next-seq fetches: blank input falls back to 'ABC',
  /// matching the React loadNextSeq (`trim() || 'ABC'`). Submit itself
  /// rejects a blank prefix (see [submitStepOne]).
  String get _effectivePrefix {
    final trimmed = state.orderPrefix.trim();
    return trimmed.isEmpty ? 'ABC' : trimmed;
  }

  void setCustomerId(String? id) =>
      state = state.copyWith(customerId: id, error: null);

  void setOrderDate(DateTime date) => state = state.copyWith(orderDate: date);

  void setPriority(String priority) =>
      state = state.copyWith(priority: priority);

  void setNotes(String notes) => state = state.copyWith(notes: notes);

  /// Port of the React setOrderPrefix: an AUTO-FILLED seq is cleared
  /// (auto numbers are prefix-specific), but a manually typed seq is
  /// kept — the user's explicit input is never discarded.
  void setOrderPrefix(String prefix) {
    final wasAuto =
        state.orderSeq.isNotEmpty && state.orderSeq == state.lastAutoSeq;
    state = state.copyWith(
      orderPrefix: prefix,
      error: null,
      orderSeq: wasAuto ? '' : state.orderSeq,
      lastAutoSeq: wasAuto ? '' : state.lastAutoSeq,
    );
  }

  void setOrderSeq(String seq) =>
      state = state.copyWith(orderSeq: seq, error: null);

  /// Port of the React loadNextSeq. Two guards make it race-free and
  /// non-destructive:
  /// - stale-response guard: a fetch started under an earlier prefix is
  ///   discarded when it resolves after the prefix changed;
  /// - lastAutoSeq guard: the result is applied only when the field is
  ///   empty or still shows the previous auto value, so a manually
  ///   typed number (before or during the fetch) is never clobbered.
  /// Failures are non-fatal — the field keeps its current value, which
  /// means auto-assign on save when empty.
  Future<void> loadNextSeq() async {
    final prefix = _effectivePrefix;
    try {
      final next = await _repo.nextSeq(prefix);
      if (_effectivePrefix != prefix) return; // stale response
      final current = state.orderSeq.trim();
      if (current.isEmpty || current == state.lastAutoSeq) {
        state = state.copyWith(
          orderSeq: next.toString(),
          lastAutoSeq: next.toString(),
        );
      }
    } catch (e, st) {
      developer.log(
        'order wizard loadNextSeq failed',
        error: e,
        stackTrace: st,
      );
    }
  }

  /// Step 1 submit — port of the React submitStepOne, including its
  /// client-side validations and messages. Creates the draft through
  /// the repository and advances to step 2; a blank seq passes null so
  /// the repository auto-assigns the next number inside create().
  Future<void> submitStepOne() async {
    if (state.submitting) return;
    final customerId = state.customerId;
    if (customerId == null || customerId.isEmpty) {
      state = state.copyWith(error: 'Please choose a customer');
      return;
    }
    final prefix = state.orderPrefix.trim();
    if (prefix.isEmpty) {
      state = state.copyWith(error: 'Order ID prefix is required (e.g. ABC)');
      return;
    }
    final seq = state.orderSeq.trim();
    if (seq.isNotEmpty) {
      final parsed = int.tryParse(seq);
      if (!RegExp(r'^\d+$').hasMatch(seq) || parsed == null || parsed < 1) {
        state = state.copyWith(
          error: 'Order ID number must be a positive whole number — or leave it empty for auto',
        );
        return;
      }
    }
    state = state.copyWith(submitting: true, error: null);
    try {
      final notes = state.notes.trim();
      final order = await _repo.create(
        OrderDraft(
          customerId: customerId,
          orderDate: state.orderDate,
          orderPrefix: prefix,
          orderSeq: seq.isEmpty ? null : int.parse(seq),
          notes: notes.isEmpty ? null : notes,
          priority: state.priority,
        ),
      );
      // Force the orders list to reload when the wizard closes.
      ref.invalidate(ordersProvider);
      state = state.copyWith(
        submitting: false,
        draftId: order.id,
        draftOrderNumber: order.orderNumber,
        currentStep: 2,
      );
    } on ValidationException catch (e, st) {
      developer.log(
        'order wizard submitStepOne validation failed',
        error: e,
        stackTrace: st,
      );
      state = state.copyWith(submitting: false, error: e.message);
    } catch (e, st) {
      developer.log(
        'order wizard submitStepOne failed',
        error: e,
        stackTrace: st,
      );
      state = state.copyWith(
        submitting: false,
        error: 'Failed to create the order',
      );
    }
  }

  void previousStep() {
    if (state.currentStep > 1) {
      state = state.copyWith(currentStep: state.currentStep - 1, error: null);
    }
  }

  /// Jumps to a step (used by later steps' submit handlers, like the
  /// React store's goToStep).
  void goToStep(int step) {
    if (step >= 1 && step <= 5) {
      state = state.copyWith(currentStep: step, error: null);
    }
  }

  /// Fresh wizard (called when the shell opens the wizard overlay).
  void reset() => state = OrderWizardState(orderDate: _today());
}

final orderWizardProvider =
    NotifierProvider<OrderWizardNotifier, OrderWizardState>(
      OrderWizardNotifier.new,
    );
