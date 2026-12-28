import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_form_field.dart';

/// Searchable customer picker — port of
/// web/src/components/CustomerCombobox.tsx.
///
/// Deliberate omissions from the React version in this leg:
/// - the "Create new customer" row is NOT ported (mid-wizard customer
///   creation is a deferred follow-up); an empty result shows a
///   non-tappable "No customers match" row instead.
/// - keyboard arrow navigation is skipped.
///
/// Outside-tap closing uses [TapRegion], which material_ui re-exports
/// through package:flutter/widgets.dart (no focus-loss fallback needed).
class CustomerCombobox extends StatefulWidget {
  final List<Customer> customers;
  final String? value;
  final ValueChanged<String?> onChanged;
  final bool enabled;
  final String hintText;

  const CustomerCombobox({
    super.key,
    required this.customers,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.hintText = 'Search customers...',
  });

  @override
  State<CustomerCombobox> createState() => _CustomerComboboxState();
}

class _CustomerComboboxState extends State<CustomerCombobox> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _controller.text = _selectedName;
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(CustomerCombobox oldWidget) {
    super.didUpdateWidget(oldWidget);
    // External selection changes (e.g. prefill) refresh the closed
    // field's display text.
    if (!_open) _syncClosedText();
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  /// "FirstName LastName" of the selected customer, or '' when the
  /// value is null / unknown.
  String get _selectedName {
    for (final c in widget.customers) {
      if (c.id == widget.value) return '${c.firstName} ${c.lastName}';
    }
    return '';
  }

  void _syncClosedText() {
    final name = _selectedName;
    if (_controller.text != name) _controller.text = name;
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus) _openDropdown();
  }

  /// Opens the dropdown and clears any stale query (React onFocus).
  /// Taps while already open keep the current query.
  void _openDropdown() {
    if (!widget.enabled || _open) return;
    setState(() {
      _open = true;
      _controller.clear();
    });
  }

  void _closeDropdown() {
    if (!_open) return;
    setState(() => _open = false);
    _syncClosedText();
  }

  void _choose(String id) {
    widget.onChanged(id);
    setState(() => _open = false);
    _controller.clear();
  }

  /// Case-insensitive filter: "firstName lastName" contains OR phone1
  /// contains the trimmed query; empty query lists everything.
  List<Customer> get _matches {
    final q = _controller.text.trim().toLowerCase();
    if (q.isEmpty) return widget.customers;
    return widget.customers.where((c) {
      final name = '${c.firstName} ${c.lastName}'.toLowerCase();
      return name.contains(q) || c.phone1.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return TapRegion(
      onTapOutside: (_) => _closeDropdown(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _controller,
            focusNode: _focusNode,
            enabled: widget.enabled,
            decoration: darkInputDecoration(hintText: widget.hintText),
            style: TextStyle(fontSize: 16, color: AppColors.neutral100),
            cursorColor: AppColors.neutral100,
            onTap: _openDropdown,
            onChanged: (_) => setState(() => _open = true),
          ),
          if (_open) _buildDropdown(_matches),
        ],
      ),
    );
  }

  Widget _buildDropdown(List<Customer> matches) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      constraints: const BoxConstraints(maxHeight: 256),
      decoration: BoxDecoration(
        color: AppColors.navy900,
        border: Border.all(color: AppColors.navy700),
        borderRadius: BorderRadius.circular(8),
        boxShadow: AppDecorations.shadowMdStrong,
      ),
      child: matches.isEmpty
          ? Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Text(
                'No customers match',
                style: TextStyle(fontSize: 14, color: AppColors.neutral500),
              ),
            )
          : ListView(
              shrinkWrap: true,
              children: [
                for (final c in matches)
                  InkWell(
                    onTap: () => _choose(c.id),
                    hoverColor: AppColors.navy800,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${c.firstName} ${c.lastName}',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.neutral300,
                            ),
                          ),
                          Text(
                            ' — ${c.phone1}',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.neutral500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
