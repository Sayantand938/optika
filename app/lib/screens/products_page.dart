import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../navigation/app_nav.dart';
import '../providers/frames_provider.dart';
import '../providers/lenses_provider.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/add_button.dart';
import '../widgets/app_search_bar.dart';
import '../widgets/async_gate.dart';
import 'frame_table.dart';
import 'lens_table.dart';

/// Products list page — port of web/src/components/ProductsPage.tsx.
/// The Frames/Lenses segmented toggle lives in nav state (like the
/// productCategory useState in React App.tsx); search filters
/// client-side, case-insensitive, over the same fields as React.
class ProductsPage extends ConsumerStatefulWidget {
  final ProductCategory category;
  final ValueChanged<ProductCategory> onCategoryChanged;
  final VoidCallback onAdd;
  final ValueChanged<String> onPreview;

  const ProductsPage({
    super.key,
    required this.category,
    required this.onCategoryChanged,
    required this.onAdd,
    required this.onPreview,
  });

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Mirrors the React filteredFrames memo: every frame field.
  static List<Frame> _filteredFrames(List<Frame> frames, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return frames;
    return frames.where((f) {
      return f.brandName.toLowerCase().contains(q) ||
          f.modelCode.toLowerCase().contains(q) ||
          f.size.toLowerCase().contains(q) ||
          f.frameCategory.label.toLowerCase().contains(q) ||
          f.gender.label.toLowerCase().contains(q) ||
          f.frameMaterial.label.toLowerCase().contains(q) ||
          f.frameShape.label.toLowerCase().contains(q) ||
          f.frameColor.label.toLowerCase().contains(q) ||
          f.warranty.label.toLowerCase().contains(q);
    }).toList();
  }

  /// Mirrors the React filteredLenses memo.
  static List<Lens> _filteredLenses(List<Lens> lenses, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return lenses;
    return lenses.where((l) {
      return l.brandName.toLowerCase().contains(q) ||
          l.modelCode.toLowerCase().contains(q) ||
          l.lensType.label.toLowerCase().contains(q) ||
          l.lensMaterial.label.toLowerCase().contains(q) ||
          l.lensCoating.label.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    // Gate only on the active category's provider (React gates on the
    // active tab too) — a lenses load failure must not block the frames
    // list and vice versa. The inactive list is unused by _buildContent.
    if (widget.category == ProductCategory.frame) {
      final framesAsync = ref.watch(framesProvider);
      return AsyncGate<List<Frame>>(
        value: framesAsync,
        errorLabel: 'Failed to load frames',
        builder: (frames) => _buildContent(frames, const []),
      );
    }
    final lensesAsync = ref.watch(lensesProvider);
    return AsyncGate<List<Lens>>(
      value: lensesAsync,
      errorLabel: 'Failed to load lenses',
      builder: (lenses) => _buildContent(const [], lenses),
    );
  }

  Widget _buildContent(List<Frame> frames, List<Lens> lenses) {
    final isFrame = widget.category == ProductCategory.frame;
    final filteredFrames = _filteredFrames(frames, _query);
    final filteredLenses = _filteredLenses(lenses, _query);
    final filteredCount = isFrame ? filteredFrames.length : filteredLenses.length;
    final totalCount = isFrame ? frames.length : lenses.length;
    final noun = isFrame ? 'frames' : 'lenses';
    return Container(
      color: AppColors.navy950,
      padding: context.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Products', style: AppText.h2),
                    const SizedBox(height: 4),
                    Text(
                      '$filteredCount of $totalCount $noun',
                      style: AppText.bodySmall,
                    ),
                  ],
                ),
              ),
              _segmented(),
            ],
          ),
          const SizedBox(height: 24),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: AppSearchBar(
                    controller: _search,
                    hintText: isFrame
                        ? 'Search by brand, model, size...'
                        : 'Search by brand, model, type, material...',
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                const SizedBox(width: 12),
                AspectRatio(
                  aspectRatio: 1,
                  child: AddButton(
                    onTap: widget.onAdd,
                    tooltip: isFrame ? 'Add frame' : 'Add lens',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: isFrame
                ? FrameTable(
                    frames: filteredFrames,
                    onRowClick: widget.onPreview,
                  )
                : LensTable(
                    lenses: filteredLenses,
                    onRowClick: widget.onPreview,
                  ),
          ),
        ],
      ),
    );
  }

  /// Frames/Lenses segmented toggle — port of the React
  /// `inline-flex rounded-lg bg-navy-800 p-1 shadow-md shadow-black/40`
  /// button pair; the active segment is `bg-navy-700 text-white` with a
  /// small shadow, inactive segments are neutral-400 text that brightens
  /// to neutral-200 on hover.
  Widget _segmented() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.navy800,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.4),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _segment('Frames', ProductCategory.frame),
          _segment('Lenses', ProductCategory.lens),
        ],
      ),
    );
  }

  ProductCategory? _hoveredCategory;

  Widget _segment(String label, ProductCategory category) {
    final active = widget.category == category;
    final hovered = _hoveredCategory == category;
    final borderRadius = BorderRadius.circular(6);
    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredCategory = category),
      onExit: (_) => setState(() => _hoveredCategory = null),
      child: Container(
        decoration: BoxDecoration(
          color: active ? AppColors.navy700 : Colors.transparent,
          borderRadius: borderRadius,
          boxShadow: active
              ? [
                  BoxShadow(
                    color: AppColors.black.withValues(alpha: 0.4),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: borderRadius,
          child: InkWell(
            onTap: () => widget.onCategoryChanged(category),
            borderRadius: borderRadius,
            hoverColor: Colors.transparent,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: active
                      ? AppColors.white
                      : hovered
                          ? AppColors.neutral200
                          : AppColors.neutral400,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
