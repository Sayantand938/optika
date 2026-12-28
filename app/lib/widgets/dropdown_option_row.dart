import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/dropdown_options_provider.dart';
import '../theme/app_theme.dart';
import 'app_form_field.dart';

/// One option row in the dropdown editor (port of the option rows in
/// web/src/components/DropdownOptionList.tsx): the label with rename
/// (inline, cascades to existing records) and delete (blocked with the
/// usage count while records still reference it). Manages its own
/// editing/busy/error state; [onMutated] lets the parent reload usage
/// counts after a successful rename or delete.
class DropdownOptionRow extends ConsumerStatefulWidget {
  final String dropdownKey;
  final String label;
  final int usageTotal;
  final String usageDetail;
  final VoidCallback onMutated;

  const DropdownOptionRow({
    super.key,
    required this.dropdownKey,
    required this.label,
    required this.usageTotal,
    required this.usageDetail,
    required this.onMutated,
  });

  @override
  ConsumerState<DropdownOptionRow> createState() => _DropdownOptionRowState();
}

class _DropdownOptionRowState extends ConsumerState<DropdownOptionRow> {
  bool _editing = false;
  bool _busy = false;
  String? _error;
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showError(Object e) {
    final message = switch (e) {
      ValidationException(:final message) => message,
      NotFoundException(:final message) => message,
      ConflictException(:final message) => message,
      _ => 'Something went wrong',
    };
    if (mounted) setState(() => _error = message);
  }

  Future<void> _handleRename() async {
    final newLabel = _controller.text.trim();
    if (newLabel.isEmpty || newLabel == widget.label) {
      setState(() => _editing = false);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(dropdownOptionsProvider.notifier)
          .renameOption(widget.dropdownKey, widget.label, newLabel);
      if (!mounted) return;
      setState(() => _editing = false);
      widget.onMutated();
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handleDelete() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(dropdownOptionsProvider.notifier)
          .deleteOption(widget.dropdownKey, widget.label);
      if (!mounted) return;
      widget.onMutated();
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.usageTotal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (_editing) ...[
              Expanded(
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  enabled: !_busy,
                  style: TextStyle(fontSize: 14, color: AppColors.white),
                  decoration: darkInputDecoration(),
                  onSubmitted: (_) => _handleRename(),
                ),
              ),
              IconButton(
                onPressed: _busy ? null : _handleRename,
                icon: Icon(
                  Icons.check,
                  size: 18,
                  color: AppColors.neutral300,
                ),
                tooltip: 'Save rename',
              ),
              IconButton(
                onPressed: _busy
                    ? null
                    : () => setState(() => _editing = false),
                icon: Icon(
                  Icons.close,
                  size: 18,
                  color: AppColors.neutral300,
                ),
                tooltip: 'Cancel rename',
              ),
            ] else ...[
              Expanded(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.neutral200,
                  ),
                ),
              ),
              IconButton(
                onPressed: _busy
                    ? null
                    : () => setState(() {
                          _editing = true;
                          _controller.text = widget.label;
                          _error = null;
                        }),
                icon: Icon(
                  Icons.edit,
                  size: 16,
                  color: AppColors.neutral400,
                ),
                tooltip: 'Rename ${widget.label}',
              ),
              IconButton(
                onPressed: (_busy || total > 0) ? null : _handleDelete,
                icon: Icon(
                  Icons.delete_outline,
                  size: 16,
                  color: AppColors.neutral400,
                ),
                tooltip: total > 0
                    ? 'Used by $total record${total == 1 ? '' : 's'} '
                          '(${widget.usageDetail})'
                    : 'Delete ${widget.label}',
              ),
            ],
          ],
        ),
        if (total > 0 && !_editing)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Text(
              'used by $total record${total == 1 ? '' : 's'} — rename to '
              'update them, delete is blocked',
              style: TextStyle(
                fontSize: AppFontSizes.caption,
                color: AppColors.neutral600,
              ),
            ),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Text(
              _error!,
              style: TextStyle(
                fontSize: AppFontSizes.caption,
                color: AppColors.red400,
              ),
            ),
          ),
      ],
    );
  }
}
