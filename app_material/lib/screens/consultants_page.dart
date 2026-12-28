import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/consultants_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/rounded_avatar.dart';
import 'consultant_form_page.dart';
import 'consultant_preview_page.dart';

/// Consultants list — stock M3 widgets only. Search filters name, role,
/// phone, email and address, case-insensitive (mirrors the old app).
/// Item tap opens the preview screen; the FAB opens the add form.
class ConsultantsPage extends ConsumerStatefulWidget {
  const ConsultantsPage({super.key});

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
          c.role.toLowerCase().contains(q) ||
          c.phone1.contains(q) ||
          (c.email?.toLowerCase().contains(q) ?? false) ||
          (c.address?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final consultantsAsync = ref.watch(consultantsProvider);
    return Scaffold(
      body: consultantsAsync.when(
        data: _buildList,
        error: (e, st) => Center(
          child: Text(
            'Failed to load consultants',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add consultant',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const ConsultantFormPage(),
          ),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(surfaceCornerRadius),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildList(List<Consultant> consultants) {
    final filtered = _filtered(consultants);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SearchBar(
                controller: _search,
                hintText: 'Search consultants',
                leading: const Icon(Icons.search),
                shape: const WidgetStatePropertyAll<OutlinedBorder?>(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(surfaceCornerRadius),
                  ),
                ),
                onChanged: (q) => setState(() => _query = q),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${filtered.length} of ${consultants.length} consultants',
                  style: text.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        'No consultants found',
                        style: text.bodyMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) =>
                          _consultantCard(filtered[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _consultantCard(Consultant c) {
    final initials =
        '${c.firstName.isNotEmpty ? c.firstName[0] : ''}'
        '${c.lastName.isNotEmpty ? c.lastName[0] : ''}';
    return Card(
      child: ListTile(
        leading: RoundedAvatar(text: initials),
        title: Text('${c.salutation} ${c.firstName} ${c.lastName}'),
        subtitle: Text('${c.role} · ${c.phone1}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ConsultantPreviewPage(consultantId: c.id),
          ),
        ),
      ),
    );
  }
}
