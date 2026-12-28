import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/customers_provider.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/add_button.dart';
import '../widgets/app_search_bar.dart';
import '../widgets/async_gate.dart';
import 'customer_table.dart';

/// Customers list page — port of web/src/components/CustomersPage.tsx.
/// Search filters name / phone / email / address, case-insensitive.
class CustomersPage extends ConsumerStatefulWidget {
  final VoidCallback onAdd;
  final ValueChanged<String> onPreview;

  const CustomersPage({
    super.key,
    required this.onAdd,
    required this.onPreview,
  });

  @override
  ConsumerState<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends ConsumerState<CustomersPage> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Customer> _filtered(List<Customer> customers) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return customers;
    return customers.where((c) {
      return c.firstName.toLowerCase().contains(q) ||
          c.lastName.toLowerCase().contains(q) ||
          c.phone1.contains(q) ||
          (c.email?.toLowerCase().contains(q) ?? false) ||
          (c.address?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final customersAsync = ref.watch(customersProvider);
    return AsyncGate<List<Customer>>(
      value: customersAsync,
      errorLabel: 'Failed to load customers',
      builder: _buildContent,
    );
  }

  Widget _buildContent(List<Customer> customers) {
    final filtered = _filtered(customers);
    return Container(
      color: AppColors.navy950,
      padding: context.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Customers', style: AppText.h2),
          const SizedBox(height: 4),
          Text(
            '${filtered.length} of ${customers.length} customers',
            style: AppText.bodySmall,
          ),
          const SizedBox(height: 24),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: AppSearchBar(
                    controller: _search,
                    hintText: 'Search by name, phone, email...',
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                const SizedBox(width: 12),
                AspectRatio(
                  aspectRatio: 1,
                  child: AddButton(
                    onTap: widget.onAdd,
                    tooltip: 'Add customer',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: CustomerTable(
              customers: filtered,
              onRowClick: widget.onPreview,
            ),
          ),
        ],
      ),
    );
  }
}
