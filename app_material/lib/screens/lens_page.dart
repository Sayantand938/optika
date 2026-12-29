import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/lenses_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/rounded_avatar.dart';
import 'lens_form_page.dart';
import 'lens_preview_page.dart';

/// Lens list — the lens catalogue (frames are no longer catalogue
/// entries; they are typed directly into the order wizard). Stock M3
/// widgets only (SearchBar, Card, ListTile). Search filters
/// client-side, case-insensitive. Cards open the preview page
/// (kebab: edit/delete); the FAB opens the add-lens form.
/// Renamed from ProductsPage (owner request: the catalogue holds
/// only lenses now).
class LensPage extends ConsumerStatefulWidget {
  const LensPage({super.key});

  @override
  ConsumerState<LensPage> createState() => _LensPageState();
}

class _LensPageState extends ConsumerState<LensPage> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  static List<Lens> _filteredLenses(List<Lens> lenses, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return lenses;
    return lenses.where((l) {
      return l.brandName.toLowerCase().contains(q) ||
          l.modelCode.toLowerCase().contains(q) ||
          l.lensType.toLowerCase().contains(q) ||
          l.lensMaterial.toLowerCase().contains(q) ||
          l.lensCoating.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ref.watch(lensesProvider).when(
            data: _buildContent,
            error: (e, st) => _error('Failed to load lenses'),
            loading: _loading,
          ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add lens',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const LensFormPage()),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(fabCornerRadius),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _error(String label) => Center(
        child: Text(
          label,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      );

  Widget _loading() => const Center(child: CircularProgressIndicator());

  Widget _buildContent(List<Lens> lenses) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final filtered = _filteredLenses(lenses, _query);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SearchBar(
                controller: _search,
                hintText: 'Search lenses',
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
                  '${filtered.length} of ${lenses.length} lenses',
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
                        'No lenses found',
                        style: text.bodyMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) => _lensCard(filtered[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lensCard(Lens l) {
    return Card(
      child: ListTile(
        leading: RoundedAvatar(text: l.brandName[0]),
        title: Text('${l.brandName} ${l.modelCode}'),
        subtitle: Text(
          '${l.lensType} · ${l.lensMaterial} · ${l.lensCoating} '
          '· Index ${l.lensIndex}',
        ),
        trailing: _price(l.mrp, l.offerPrice),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => LensPreviewPage(lensId: l.id),
          ),
        ),
      ),
    );
  }

  /// Offer price with the MRP struck through when a discount exists.
  Widget _price(double mrp, double offerPrice) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '₹${formatEnIn(offerPrice)}',
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        if (offerPrice < mrp)
          Text(
            '₹${formatEnIn(mrp)}',
            style: text.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              decoration: TextDecoration.lineThrough,
            ),
          ),
      ],
    );
  }
}
