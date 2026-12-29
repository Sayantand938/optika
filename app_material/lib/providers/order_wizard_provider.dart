import 'dart:developer' as developer;

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'order_wizard_state.dart';
import 'orders_provider.dart';

export 'order_wizard_state.dart';

DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

class OrderWizardNotifier extends Notifier<OrderWizardState> {
  @override
  OrderWizardState build() => OrderWizardState(orderDate: _today());

  OrderRepository get _repo => ref.read(orderRepositoryProvider);

  /// Prefix used for next-seq fetches: blank input falls back to 'ABC'.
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

  /// Sets the Order ID prefix (the step-1 Prefix section). When the
  /// prefix changes, a stale auto-filled seq is cleared (auto numbers
  /// are prefix-specific) so the blur refetch fills the right one; a
  /// manually typed seq is kept as a manual value.
  void setOrderPrefix(String value) {
    final prefix = value.trim();
    if (prefix == state.orderPrefix) return;
    final wasAuto = state.orderSeq.isNotEmpty &&
        state.orderSeq == state.lastAutoSeq;
    state = state.copyWith(
      orderPrefix: prefix,
      orderSeq: wasAuto ? '' : state.orderSeq,
      lastAutoSeq: wasAuto ? '' : state.lastAutoSeq,
      error: null,
    );
  }

  /// Sets the Order ID suffix / sequence number (the step-1 Suffix
  /// section). A value that still equals the last auto-filled number
  /// keeps its auto status; anything else is a manual edit, so a
  /// later auto-fill can never clobber it. Empty means auto-assign.
  void setOrderSeq(String value) {
    final seq = value.trim();
    final stillAuto = seq.isNotEmpty && seq == state.lastAutoSeq;
    state = state.copyWith(
      orderSeq: seq,
      lastAutoSeq: stillAuto ? seq : '',
      error: null,
    );
  }

  /// Auto-fills the next sequence number for the current prefix. Two
  /// guards make it race-free and non-destructive:
  /// - stale-response guard: a fetch started under an earlier prefix
  ///   is discarded when it resolves after the prefix changed;
  /// - lastAutoSeq guard: the result is applied only when the field is
  ///   empty or still shows the previous auto value.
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

  /// Loads an existing draft order into the wizard for editing
  /// (preview kebab → Edit order). Prefills every step-1 field, marks
  /// the order as the edit target, and sets draftId/draftOrderNumber
  /// so step 2's submit updates the same order. The order's existing
  /// number is treated as a manual value (lastAutoSeq stays empty) so
  /// the auto-fill never clobbers it.
  void loadForEdit(Order order) {
    state = OrderWizardState(
      currentStep: 1,
      customerId: order.customerId,
      orderDate: order.orderDate,
      priority: order.priority,
      notes: order.notes ?? '',
      orderPrefix: order.orderPrefix,
      orderSeq: order.orderSeq.toString(),
      draftId: order.id,
      draftOrderNumber: order.orderNumber,
      editingOrderId: order.id,
    );
  }

  /// Step 1 submit — client-side validations, then creates the draft
  /// (create mode) or updates the existing order's header (edit mode)
  /// through the repository and advances to step 2. A blank seq in
  /// create mode passes null so the repository auto-assigns; in edit
  /// mode the seq is required (an existing order always has a number).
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
          error:
              'Order ID number must be a positive whole number — or leave it empty for auto',
        );
        return;
      }
    }
    if (state.isEditing && seq.isEmpty) {
      state = state.copyWith(
        error: 'Order ID number is required when editing',
      );
      return;
    }
    state = state.copyWith(submitting: true, error: null);
    try {
      final notes = state.notes.trim();
      if (state.isEditing) {
        await _repo.updateHeader(
          state.editingOrderId!,
          OrderHeaderDraft(
            customerId: customerId,
            orderDate: state.orderDate,
            orderPrefix: prefix,
            orderSeq: int.parse(seq),
            notes: notes.isEmpty ? null : notes,
            priority: state.priority,
          ),
        );
      } else {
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
        state = state.copyWith(
          draftId: order.id,
          draftOrderNumber: order.orderNumber,
        );
      }
      // Force the orders list to reload when the wizard closes.
      ref.invalidate(ordersProvider);
      state = state.copyWith(submitting: false, currentStep: 2);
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
        error: state.isEditing
            ? 'Failed to update the order'
            : 'Failed to create the order',
      );
    }
  }

  void previousStep() {
    if (state.currentStep > 1) {
      state = state.copyWith(currentStep: state.currentStep - 1, error: null);
    }
  }

  /// Jumps to a step (used by later steps' submit handlers).
  void goToStep(int step) {
    if (step >= 1 && step <= 5) {
      state = state.copyWith(currentStep: step, error: null);
    }
  }

  /// Fresh wizard (called when the orders FAB opens the wizard).
  void reset() => state = OrderWizardState(orderDate: _today());

  /// Discards the draft created in step 1 (create mode) through the
  /// repository, reloads the orders list, and resets the wizard. In
  /// edit mode no deletion happens (the order pre-existed); the
  /// wizard simply resets. Failures set [state.error].
  Future<void> discardDraft() async {
    final draftId = state.draftId;
    if (draftId != null && !state.isEditing) {
      try {
        await _repo.delete(draftId);
      } on ValidationException catch (e, st) {
        developer.log(
          'order wizard discardDraft refused',
          error: e,
          stackTrace: st,
        );
        state = state.copyWith(error: e.message);
        return;
      } catch (e, st) {
        developer.log(
          'order wizard discardDraft failed',
          error: e,
          stackTrace: st,
        );
        state = state.copyWith(error: 'Failed to discard the draft');
        return;
      }
      ref.invalidate(ordersProvider);
    }
    reset();
  }
}

final orderWizardProvider =
    NotifierProvider<OrderWizardNotifier, OrderWizardState>(
      OrderWizardNotifier.new,
    );
