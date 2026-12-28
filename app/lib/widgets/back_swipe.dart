import 'package:material_ui/material_ui.dart';

/// Swipe-left-to-go-back wrapper (mobile) — port of
/// web/src/components/BackSwipe.tsx. When a screen has a back action
/// (preview pages, forms), a leftward swipe past the threshold triggers
/// it — the same as tapping the back button. Right swipes and short
/// drags are ignored; vertical scrolling is unaffected.
class BackSwipe extends StatefulWidget {
  final Widget child;
  final VoidCallback onBack;

  const BackSwipe({
    super.key,
    required this.child,
    required this.onBack,
  });

  @override
  State<BackSwipe> createState() => _BackSwipeState();
}

class _BackSwipeState extends State<BackSwipe> {
  double _dragDx = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: (_) => _dragDx = 0,
      onHorizontalDragUpdate: (details) => _dragDx += details.delta.dx,
      onHorizontalDragEnd: (details) {
        // A deliberate left drag past 80px, or a leftward fling.
        final flung =
            details.primaryVelocity != null && details.primaryVelocity! < -300;
        if (_dragDx < -80 || flung) widget.onBack();
        _dragDx = 0;
      },
      onHorizontalDragCancel: () => _dragDx = 0,
      child: widget.child,
    );
  }
}
