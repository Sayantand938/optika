import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/frames_provider.dart';
import '../providers/lenses_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/rounded_avatar.dart';
import 'frame_form_page.dart';
import 'frame_preview_page.dart';
import 'lens_form_page.dart';
import 'lens_preview_page.dart';

/// Which catalogue the products page is showing.
enum ProductCategory { frames, lenses }

/// Products list — stock M3 widgets only (SegmentedButton, SearchBar,
/// Card, ListTile). Frames/Lenses toggle mirrors the old app's
/// category switch; search filters client-side, case-insensitive.
/// Cards open the preview pages (kebab: edit/delete); the FAB opens
/// the add form for the active category.
class ProductsPage extends ConsumerStatefulWidget {
  const ProductsPage({super.key});

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  final _search = TextEditingController();
  String _query = '';
  var _category = ProductCategory.frames;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  static List<Frame> _filteredFrames(List<Frame> frames, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return frames;
    return frames.where((f) {
      return f.brandName.toLowerCase().contains(q) ||
          f.modelCode.toLowerCase().contains(q) ||
          f.size.toLowerCase().contains(q) ||
          f.frameCategory.toLowerCase().contains(q) ||
          f.gender.toLowerCase().contains(q) ||
          f.frameMaterial.toLowerCase().contains(q) ||
          f.frameShape.toLowerCase().contains(q) ||
          f.frameColor.toLowerCase().contains(q) ||
          f.warranty.toLowerCase().contains(q);
    }).toList();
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
    // Gate only on the active category's provider — a lenses load
    // failure must not block the frames list and vice versa.
    return Scaffold(
      body: _category == ProductCategory.frames
          ? ref.watch(framesProvider).when(
              data: (frames) => _buildContent(frames, const []),
              error: (e, st) => _error('Failed to load frames'),
              loading: _loading,
            )
          : ref.watch(lensesProvider).when(
              data: (lenses) => _buildContent(const [], lenses),
              error: (e, st) => _error('Failed to load lenses'),
              loading: _loading,
            ),
      floatingActionButton: FloatingActionButton(
        tooltip: _category == ProductCategory.frames
            ? 'Add frame'
            : 'Add lens',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => _category == ProductCategory.frames
                ? const FrameFormPage()
                : const LensFormPage(),
          ),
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

  /// Switcher styling that matches the app's design language: full
  /// width (expandedInsets), 25% corner radius (buttonCornerRadius,
  /// like every button), hairline outline, and the white selected
  /// segment (navAccent/onNavAccent) like the bottom-nav pill.
  ButtonStyle _switcherStyle(ColorScheme scheme) {
    return ButtonStyle(
      shape: const WidgetStatePropertyAll<OutlinedBorder?>(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(buttonCornerRadius),
        ),
      ),
      side: WidgetStatePropertyAll<BorderSide>(
        BorderSide(color: scheme.outlineVariant),
      ),
      elevation: const WidgetStatePropertyAll<double>(0),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? navAccent
            : Colors.transparent,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? onNavAccent
            : scheme.onSurfaceVariant,
      ),
      padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  Widget _buildContent(List<Frame> frames, List<Lens> lenses) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isFrames = _category == ProductCategory.frames;
    final filteredFrames = _filteredFrames(frames, _query);
    final filteredLenses = _filteredLenses(lenses, _query);
    final count =
        isFrames ? filteredFrames.length : filteredLenses.length;
    final total = isFrames ? frames.length : lenses.length;
    final noun = isFrames ? 'frames' : 'lenses';
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SegmentedButton<ProductCategory>(
                segments: const [
                  ButtonSegment(
                    value: ProductCategory.frames,
                    label: Text('Frames'),
                    icon: Icon(Icons.visibility_outlined),
                  ),
                  ButtonSegment(
                    value: ProductCategory.lenses,
                    label: Text('Lenses'),
                    icon: Icon(Icons.circle_outlined),
                  ),
                ],
                selected: {_category},
                showSelectedIcon: false,
                expandedInsets: EdgeInsets.zero,
                onSelectionChanged: (s) =>
                    setState(() => _category = s.first),
                style: _switcherStyle(scheme),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: SearchBar(
                controller: _search,
                hintText: isFrames ? 'Search frames' : 'Search lenses',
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
                  '$count of $total $noun',
                  style: text.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: count == 0
                  ? Center(
                      child: Text(
                        'No $noun found',
                        style: text.bodyMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: count,
                      itemBuilder: (context, i) => isFrames
                          ? _frameCard(filteredFrames[i])
                          : _lensCard(filteredLenses[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _frameCard(Frame f) {
    return Card(
      child: ListTile(
        leading: RoundedAvatar(text: f.brandName[0]),
        title: Text('${f.brandName} ${f.modelCode}'),
        subtitle: Text(
          '${f.frameCategory} · ${f.frameShape} · ${f.frameColor} · ${f.size}',
        ),
        trailing: _price(f.mrp, f.offerPrice),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => FramePreviewPage(frameId: f.id),
          ),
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
          '· Index ${l.lensIndex.toStringAsFixed(2)}',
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
