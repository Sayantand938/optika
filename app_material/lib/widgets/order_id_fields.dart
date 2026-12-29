import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/order_wizard_provider.dart';

/// Wizard step 1 Order ID — owner-requested layout: ONE row that
/// reads like a single field (`ABC-101`) but has TWO separately
/// editable sections, a **Prefix** input and a **Suffix** (sequence
/// number) input joined by a dash. The suffix auto-fills with the
/// next number for the prefix (on open and on blur when empty),
/// stays fully editable, and a manual edit is never clobbered by
/// the auto-fill (the notifier's lastAutoSeq guard). Changing the
/// prefix clears a stale auto suffix so the blur refetch fills the
/// right number. Extracted from the step-1 page to keep both files
/// under the 300-line limit (Rule 3).
class OrderIdFields extends ConsumerStatefulWidget {
  const OrderIdFields({super.key});

  @override
  ConsumerState<OrderIdFields> createState() => _OrderIdFieldsState();
}

class _OrderIdFieldsState extends ConsumerState<OrderIdFields> {
  late final TextEditingController _prefixController;
  late final TextEditingController _seqController;
  late final FocusNode _prefixFocus;
  late final FocusNode _seqFocus;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    final s = ref.read(orderWizardProvider);
    _prefixController = TextEditingController(text: s.orderPrefix)
      ..addListener(() {
        if (!_syncing) {
          ref
              .read(orderWizardProvider.notifier)
              .setOrderPrefix(_prefixController.text);
        }
      });
    _seqController = TextEditingController(text: s.orderSeq)
      ..addListener(() {
        if (!_syncing) {
          ref
              .read(orderWizardProvider.notifier)
              .setOrderSeq(_seqController.text);
        }
      });
    _prefixFocus = FocusNode()..addListener(_onBlur);
    _seqFocus = FocusNode()..addListener(_onBlur);

    // Preload the next auto number so the row opens showing the full
    // ID (e.g. ABC-1) instead of just the prefix. Skipped when a
    // number is already assigned (e.g. returning from step 2 or
    // editing an existing draft).
    if (s.orderSeq.trim().isEmpty && s.orderPrefix.trim().isNotEmpty) {
      ref.read(orderWizardProvider.notifier).loadNextSeq();
    }
  }

  @override
  void dispose() {
    _prefixController.dispose();
    _seqController.dispose();
    _prefixFocus.dispose();
    _seqFocus.dispose();
    super.dispose();
  }

  /// Blur of either section: re-sync any section that missed an
  /// external update while it held focus, then auto-fill the next seq
  /// when no number is assigned yet (loadNextSeq updates state; the
  /// ref.listen sync refreshes the suffix field once it resolves).
  void _onBlur() {
    if (_prefixFocus.hasFocus || _seqFocus.hasFocus) return;
    final s = ref.read(orderWizardProvider);
    _syncFrom(s);
    if (s.orderSeq.trim().isEmpty && s.orderPrefix.trim().isNotEmpty) {
      ref.read(orderWizardProvider.notifier).loadNextSeq();
    }
  }

  /// Copies external state into the controllers, skipping the section
  /// the user is currently editing. Never called during build — writing
  /// controller.text mid-build marks the ancestor Form dirty and the
  /// framework throws (the sync lives in a ref.listen callback and in
  /// _onBlur instead).
  void _syncFrom(OrderWizardState s) {
    if (!_prefixFocus.hasFocus && _prefixController.text != s.orderPrefix) {
      _syncing = true;
      _prefixController.text = s.orderPrefix;
      _syncing = false;
    }
    if (!_seqFocus.hasFocus && _seqController.text != s.orderSeq) {
      _syncing = true;
      _seqController.text = s.orderSeq;
      _syncing = false;
    }
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  /// The suffix is optional (empty = auto-assign on save) but must be
  /// a positive whole number when present.
  String? _seqValidator(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return null;
    final parsed = int.tryParse(t);
    if (parsed == null || parsed < 1 || !RegExp(r'^\d+$').hasMatch(t)) {
      return 'Positive whole number, or empty for auto';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(orderWizardProvider);

    // External state -> controllers (the auto-filled number), never
    // while the user edits that section. Runs in a listener, not
    // inline in build — see _syncFrom.
    ref.listen(orderWizardProvider, (previous, next) {
      if (mounted) _syncFrom(next);
    });

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: TextFormField(
            controller: _prefixController,
            focusNode: _prefixFocus,
            decoration: const InputDecoration(
              labelText: 'Prefix',
              hintText: 'e.g. ABC',
            ),
            validator: _required,
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(8, 22, 8, 0),
          child: Text('-'),
        ),
        Expanded(
          flex: 2,
          child: TextFormField(
            controller: _seqController,
            focusNode: _seqFocus,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Suffix',
              hintText: 'auto',
            ),
            validator: _seqValidator,
          ),
        ),
      ],
    );
  }
}
