import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// One label/value pair in a preview card — port of
/// web/src/components/DetailRow.tsx. Empty values render as "—".
class DetailRow extends StatelessWidget {
  final String label;
  final String? value;
  final bool fullWidth;

  const DetailRow({
    super.key,
    required this.label,
    required this.value,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final display = (value == null || value!.trim().isEmpty) ? '—' : value!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.detailLabel),
          const SizedBox(height: 4),
          Text(display, style: AppText.detailValue),
        ],
      ),
    );
  }
}
