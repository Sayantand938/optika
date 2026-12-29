import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import 'rounded_avatar.dart';

/// Searchable customer picker (user-requested combobox — a
/// custom-component exception like PremiumBottomNav / RoundedAvatar,
/// composed from stock widgets: TextField, TapRegion, Card, ListTile).
///
/// Results appear inline below the field only while the user is
/// searching (non-empty query) — focusing an empty field shows
/// nothing. When nothing matches, an inline 'Add customer' row fires
/// [onAddCustomer] with the query so the caller can push the customer
/// form. The field text follows [selectedId] — including external
/// changes, so a customer saved on the add page comes back prefilled.
class CustomerCombobox extends StatefulWidget {
  const CustomerCombobox({
    super.key,
    required this.customers,
    required this.selectedId,
    required this.onSelected,
    required this.onAddCustomer,
    this.enabled = true,
  });

  final List<Customer> customers;
  final String? selectedId;

  /// Null clears the selection (the suffix clear button).
  final ValueChanged<String?> onSelected;

  /// Fired with the current search text from the inline add row.
  final ValueChanged<String> onAddCustomer;
  final bool enabled;

  @override
  State<CustomerCombobox> createState() => _CustomerComboboxState();
}

class _CustomerComboboxState extends State<CustomerCombobox> {
  late final TextEditingController _search;
  late final FocusNode _focus;
  var _open = false;
  var _syncing = false;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: _nameOf(widget.selectedId))
      ..addListener(_onSearchEdited);
    _focus = FocusNode()
      ..addListener(() {
        if (_focus.hasFocus && !_open) setState(() => _open = true);
      });
  }

  @override
  void didUpdateWidget(covariant CustomerCombobox oldWidget) {
    super.didUpdateWidget(oldWidget);
    // External selection change (e.g. returning from the add-customer
    // page with a freshly saved customer) → show its name.
    if (widget.selectedId != oldWidget.selectedId) {
      _syncing = true;
      _search.text = _nameOf(widget.selectedId);
      _syncing = false;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _focus.dispose();
    super.dispose();
  }

  String _nameOf(String? id) {
    if (id == null) return '';
    for (final c in widget.customers) {
      if (c.id == id) return _displayName(c);
    }
    return '';
  }

  static String _displayName(Customer c) =>
      '${c.salutation} ${c.firstName} ${c.lastName}';

  static String _initials(Customer c) =>
      '${c.firstName.isNotEmpty ? c.firstName[0] : ''}'
      '${c.lastName.isNotEmpty ? c.lastName[0] : ''}';

  void _onSearchEdited() {
    if (_syncing) return;
    setState(() {}); // refilter
  }

  void _select(String? id) {
    widget.onSelected(id);
    _focus.unfocus();
    setState(() => _open = false);
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final matches = [
      for (final c in widget.customers)
        if (query.isNotEmpty &&
            _displayName(c).toLowerCase().contains(query))
          c,
    ];

    return TapRegion(
      onTapOutside: (_) {
        _focus.unfocus();
        if (_open) setState(() => _open = false);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _search,
            focusNode: _focus,
            enabled: widget.enabled,
            decoration: InputDecoration(
              labelText: 'Customer',
              hintText:
                  widget.enabled ? 'Search customers...' : 'Loading customers...',
              suffixIcon: widget.selectedId != null
                  ? IconButton(
                      tooltip: 'Clear customer',
                      icon: const Icon(Icons.close),
                      onPressed: () => _select(null),
                    )
                  : null,
            ),
          ),
          if (_open && query.isNotEmpty) ...[
            const SizedBox(height: 4),
            Card(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    for (final c in matches)
                      ListTile(
                        leading: RoundedAvatar(text: _initials(c)),
                        title: Text(_displayName(c)),
                        subtitle: Text(c.phone1),
                        selected: c.id == widget.selectedId,
                        onTap: () => _select(c.id),
                      ),
                    if (matches.isEmpty)
                      ListTile(
                        leading: const Icon(Icons.person_add),
                        title: Text('Add customer "${_search.text.trim()}"'),
                        onTap: () {
                          final q = _search.text.trim();
                          _focus.unfocus();
                          setState(() => _open = false);
                          widget.onAddCustomer(q);
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
