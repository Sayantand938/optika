import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/dropdown_options_provider.dart';
import 'dropdown_option_list.dart';

/// Settings → Dropdowns: the managed option lists grouped under
/// section headings (see [DropdownCatalog.groups]), each list an
/// accordion. Until the managed lists load (or if the load fails),
/// the catalog defaults are shown so the section is never empty.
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
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in DropdownCatalog.groups.entries) ...[
          if (group.key != DropdownCatalog.groups.keys.first)
            const SizedBox(height: 20),
          Text(
            group.key,
            style: text.titleMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          for (final key in group.value) ...[
            _accordionRow(
              context,
              key,
              managed[key] ?? DropdownCatalog.defaultsFor(key),
            ),
            const SizedBox(height: 8),
          ],
        ],
        if (labelsAsync.isLoading)
          Text(
            'Loading options…',
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
      ],
    );
  }

  Widget _accordionRow(BuildContext context, String key, List<String> labels) {
    final open = _openKey == key;
    final displayName = DropdownCatalog.displayName(key);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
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
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      displayName,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${labels.length} option${labels.length == 1 ? '' : 's'}',
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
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
