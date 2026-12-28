import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Hover feedback for a non-clickable row (React `tableRowHover`
/// transition-colors). Rows have no onTap, so a plain InkWell would
/// never paint its hover color — this paints it directly.
class HoverRow extends StatefulWidget {
  final Color stripe;
  final Widget child;

  const HoverRow({super.key, required this.stripe, required this.child});

  @override
  State<HoverRow> createState() => _HoverRowState();
}

class _HoverRowState extends State<HoverRow> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        color: _hovering ? AppDecorations.rowHover : widget.stripe,
        child: widget.child,
      ),
    );
  }
}
