import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/dropdown_options_provider.dart';
import '../theme/app_theme.dart';
import 'dropdown_option_list.dart';

/// Settings → Dropdowns: the 14 managed option lists as an accordion
/// (port of web/src/components/DropdownManager.tsx). Until the managed
/// lists load (or if the load fails), the catalog defaults are shown
/// so the section is never empty.
class DropdownManager extends ConsumerStatefulWidget {
  const DropdownManager({super.key});

  @override
  ConsumerState<DropdownManager> createState() => _DropdownManagerState();
}

class _DropdownManagerState extends ConsumerState<DropdownManager> {
  String? _openKey;

  @override
  Widget build(BuildContext context) {
    final labelsAsync = ref.watch(dropdownOptionsProvider);
    final managed = labelsAsync.asData?.value ?? const {};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final key in DropdownCatalog.keys) ...[
          _accordionRow(
            key,
            managed[key] ?? DropdownCatalog.defaultsFor(key),
          ),
          const SizedBox(height: 8),
        ],
        if (labelsAsync.isLoading)
          Text(
            'Loading options…',
            style: TextStyle(
              fontSize: AppFontSizes.caption,
              color: AppColors.neutral500,
            ),
          ),
      ],
    );
  }

  Widget _accordionRow(String key, List<String> labels) {
    final open = _openKey == key;
    final displayName = DropdownCatalog.displayName(key);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.navy900,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppDecorations.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _openKey = open ? null : key),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              child: Row(
                children: [
                  Icon(
                    open ? Icons.expand_more : Icons.chevron_right,
                    size: 20,
                    color: AppColors.neutral500,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      displayName,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFontSizes.body,
                        fontWeight: FontWeight.w500,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${labels.length} option${labels.length == 1 ? '' : 's'}',
                    style: TextStyle(
                      fontSize: AppFontSizes.caption,
                      color: AppColors.neutral500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (open)
            DropdownOptionList(
              dropdownKey: key,
              displayName: displayName,
              labels: labels,
            ),
        ],
      ),
    );
  }
}
