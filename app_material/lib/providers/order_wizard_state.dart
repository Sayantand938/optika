/// State for the order wizard — split from order_wizard_provider.dart
/// to keep both files under the 300-line limit (Rule 3).
///
/// Steps are 1-based (1..5). [editingOrderId] is null in create mode
/// (the FAB flow: step 1 creates a new draft); non-null in edit mode
/// (the preview kebab flow: step 1 updates the existing draft's
/// header via the engine's updateHeader).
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
  /// auto-fill only ever replaces the field when it is empty or still
  /// shows the previous auto value, so a manually typed number is
  /// never clobbered.
  final String lastAutoSeq;
  final bool submitting;

  /// Clean user-facing message (Rule 6); full errors are logged.
  final String? error;

  /// Id of the draft created by [OrderWizardNotifier.submitStepOne]
  /// (create mode) or loaded by [OrderWizardNotifier.loadForEdit]
  /// (edit mode). Step 2's submit reads this to know which order to
  /// update.
  final String? draftId;

  /// Human-readable number of the draft (e.g. 'ABC-8').
  final String? draftOrderNumber;

  /// Id of the order being edited; null when creating a new order.
  final String? editingOrderId;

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
    this.editingOrderId,
  });

  /// True when the wizard is editing an existing draft (preview kebab
  /// → Edit order) rather than creating a new one (orders FAB).
  bool get isEditing => editingOrderId != null;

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
    Object? editingOrderId = _unset,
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
      editingOrderId: editingOrderId == _unset
          ? this.editingOrderId
          : editingOrderId as String?,
    );
  }
}

/// Display labels for priority values — unknown (managed dropdown)
/// labels render raw, like the old app's PRIORITY_LABELS fallback.
const priorityDisplayLabels = <String, String>{
  'normal': 'Normal',
  'urgent': 'Urgent',
};

String priorityDisplayLabel(String label) =>
    priorityDisplayLabels[label] ?? label;
