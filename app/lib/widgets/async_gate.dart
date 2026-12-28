import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Gates content on an [AsyncValue]: a spinner while loading with no
/// data yet, an error message on error with no data, otherwise the
/// built content. Keeps loading/error handling identical across screens
/// now that providers are async (engine repository contracts).
class AsyncGate<T> extends StatelessWidget {
  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final String errorLabel;

  const AsyncGate({
    super.key,
    required this.value,
    required this.builder,
    this.errorLabel = 'Failed to load data',
  });

  @override
  Widget build(BuildContext context) {
    final v = value;
    if (v.isLoading && !v.hasValue) {
      return const Center(child: CircularProgressIndicator());
    }
    if (v.hasError && !v.hasValue) {
      return Center(
        child: Text(
          errorLabel,
          style: const TextStyle(
            fontSize: AppFontSizes.label,
            color: AppColors.red400,
          ),
        ),
      );
    }
    return builder(v.requireValue);
  }
}
