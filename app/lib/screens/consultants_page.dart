import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/consultants_provider.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/add_button.dart';
import '../widgets/app_search_bar.dart';
import '../widgets/async_gate.dart';
import 'consultant_table.dart';

/// Consultants list page — port of web/src/components/ConsultantsPage.tsx.
/// Search filters name / role / phone / email / address, case-insensitive.
class ConsultantsPage extends ConsumerStatefulWidget {
  final VoidCallback onAdd;
  final ValueChanged<String> onPreview;

  const ConsultantsPage({
    super.key,
    required this.onAdd,
    required this.onPreview,
  });

  @override
  ConsumerState<ConsultantsPage> createState() => _ConsultantsPageState();
}

class _ConsultantsPageState extends ConsumerState<ConsultantsPage> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Consultant> _filtered(List<Consultant> consultants) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return consultants;
    return consultants.where((c) {
      return c.firstName.toLowerCase().contains(q) ||
          c.lastName.toLowerCase().contains(q) ||
          c.role.label.toLowerCase().contains(q) ||
          c.phone1.contains(q) ||
          (c.email?.toLowerCase().contains(q) ?? false) ||
          (c.address?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final consultantsAsync = ref.watch(consultantsProvider);
    return AsyncGate<List<Consultant>>(
      value: consultantsAsync,
      errorLabel: 'Failed to load consultants',
      builder: _buildContent,
    );
  }

  Widget _buildContent(List<Consultant> consultants) {
    final filtered = _filtered(consultants);
    return Container(
      color: AppColors.navy950,
      padding: context.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Consultants', style: AppText.h2),
          const SizedBox(height: 4),
          Text(
            '${filtered.length} of ${consultants.length} consultants',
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
                    hintText: 'Search by name, role, phone...',
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                const SizedBox(width: 12),
                AspectRatio(
                  aspectRatio: 1,
                  child: AddButton(
                    onTap: widget.onAdd,
                    tooltip: 'Add consultant',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ConsultantTable(
              consultants: filtered,
              onRowClick: widget.onPreview,
            ),
          ),
        ],
      ),
    );
  }
}
