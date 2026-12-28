import 'package:material_ui/material_ui.dart';

/// Responsive breakpoints for the app shell and screens.
///
/// - expanded (>= 800): desktop — fixed sidebar, data tables, 32px padding
/// - below 800: drawer navigation behind a hamburger app bar, and the
///   data tables switch to card lists
/// - compact (< 600): phone — 16px page padding
/// - expanded (>= 800): desktop — fixed sidebar, data tables, 32px padding
/// - below 800: drawer navigation behind a hamburger app bar, and the
///   data tables switch to card lists
abstract final class Breakpoints {
  static const compact = 600.0;
  static const expanded = 800.0;
}

extension ResponsiveX on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  /// Phone-width layout: tight padding, single-column grids.
  bool get isCompact => screenWidth < Breakpoints.compact;

  /// Desktop layout: fixed sidebar and data tables.
  bool get isExpanded => screenWidth >= Breakpoints.expanded;

  /// Standard page padding — 16px on phones, 32px otherwise
  /// (ports the React `p-8` / responsive padding).
  EdgeInsets get pagePadding =>
      isCompact ? const EdgeInsets.all(16) : const EdgeInsets.all(32);
}
