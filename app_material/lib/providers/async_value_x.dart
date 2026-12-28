import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Small helpers for reading [AsyncValue] lists at watch sites.
extension AsyncValueListX<T> on AsyncValue<List<T>> {
  /// The loaded list, or an empty list while loading / on error.
  List<T> get dataOrEmpty => switch (this) {
    AsyncData(:final value) => value,
    _ => <T>[],
  };
}
