import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Search input with a leading icon — port of web/src/components/SearchBar.tsx.
/// Flat raised-surface fill (--color-surface #13151C) with a hairline
/// border and radius 12; white focus ring matches the form inputs.
/// The controller is owned by the parent page (controlled component).
class AppSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final String hintText;

  const AppSearchBar({
    super.key,
    required this.controller,
    this.onChanged,
    this.hintText = 'Search...',
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 16, color: AppColors.neutral100),
      cursorColor: AppColors.neutral100,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(fontSize: 16, color: AppColors.neutral500),
        prefixIcon: const Icon(
          Icons.search,
          size: 20,
          color: AppColors.neutral500,
        ),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        border: _border(AppDecorations.hairline),
        enabledBorder: _border(AppDecorations.hairline),
        focusedBorder: _border(AppDecorations.focusRing, width: 2),
      ),
    );
  }

  static OutlineInputBorder _border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
}
