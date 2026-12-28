import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/dropdown_options_provider.dart';
import '../theme/app_theme.dart';
import 'app_button.dart';
import 'app_form_field.dart';
import 'dropdown_option_row.dart';

/// The expanded editor for one dropdown (port of web/src/components/
/// DropdownOptionList.tsx): the option rows plus the add form. Usage
/// counts are loaded per option; unknown counts (e.g. pre-migration)
/// leave deletes to surface the server's error instead of being
/// pre-blocked.
class DropdownOptionList extends ConsumerStatefulWidget {
  final String dropdownKey;
  final String displayName;
  final List<String> labels;

  const DropdownOptionList({
    super.key,
    required this.dropdownKey,
    required this.displayName,
    required this.labels,
  });

  @override
  ConsumerState<DropdownOptionList> createState() =>
      _DropdownOptionListState();
}

class _DropdownOptionListState extends ConsumerState<DropdownOptionList> {
  /// label -> per-column counts; null = unknown (e.g. pre-migration).
  Map<String, Map<String, int>?> _usage = {};
  final _newLabelController = TextEditingController();
  bool _busy = false;
  ({bool ok, String text})? _message;

  @override
  void initState() {
    super.initState();
    _loadUsage();
  }

  @override
  void didUpdateWidget(DropdownOptionList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.labels != widget.labels) _loadUsage();
  }

  @override
  void dispose() {
    _newLabelController.dispose();
    super.dispose();
  }

  Future<void> _loadUsage() async {
    final notifier = ref.read(dropdownOptionsProvider.notifier);
    final entries = await Future.wait([
      for (final label in widget.labels) _fetchOne(notifier, label),
    ]);
    if (!mounted) return;
    setState(() => _usage = Map.fromEntries(entries));
  }

  Future<MapEntry<String, Map<String, int>?>> _fetchOne(
    DropdownOptionsNotifier notifier,
    String label,
  ) async {
    try {
      return MapEntry(
        label,
        await notifier.fetchUsage(widget.dropdownKey, label),
      );
    } catch (_) {
      return MapEntry(label, null);
    }
  }

  int _usageTotal(String label) {
    final counts = _usage[label];
    if (counts == null) return 0;
    return counts.values.fold(0, (sum, n) => sum + n);
  }

  String _usageDetail(String label) {
    final counts = _usage[label];
    if (counts == null) return '';
    return counts.entries.map((e) => '${e.key}: ${e.value}').join(', ');
  }

  Future<void> _handleAdd() async {
    final label = _newLabelController.text.trim();
    if (label.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await ref
          .read(dropdownOptionsProvider.notifier)
          .addOption(widget.dropdownKey, label);
      _newLabelController.clear();
      if (mounted) {
        setState(() {
          _message = (ok: true, text: 'Added "$label" to ${widget.displayName}');
        });
      }
    } on ValidationException catch (e) {
      if (mounted) setState(() => _message = (ok: false, text: e.message));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppDecorations.overlay(0x0F)),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final label in widget.labels)
            DropdownOptionRow(
              key: ValueKey(label),
              dropdownKey: widget.dropdownKey,
              label: label,
              usageTotal: _usageTotal(label),
              usageDetail: _usageDetail(label),
              onMutated: _loadUsage,
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _newLabelController,
                  enabled: !_busy,
                  style: TextStyle(fontSize: 14, color: AppColors.white),
                  decoration: darkInputDecoration(
                    hintText:
                        'New ${widget.displayName.toLowerCase()} option',
                  ),
                  onSubmitted: (_) => _handleAdd(),
                ),
              ),
              const SizedBox(width: 8),
              AppButton(
                label: 'Add',
                icon: Icons.add,
                dense: true,
                onTap: _handleAdd,
              ),
            ],
          ),
          if (_message != null) ...[
            const SizedBox(height: 8),
            Text(
              _message!.text,
              style: TextStyle(
                fontSize: AppFontSizes.caption,
                color: _message!.ok ? AppColors.green400 : AppColors.red400,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
