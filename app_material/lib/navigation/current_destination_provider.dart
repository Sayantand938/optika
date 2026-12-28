import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_destination.dart';

/// Currently selected top-level destination.
class CurrentDestination extends Notifier<AppDestination> {
  @override
  AppDestination build() => AppDestination.dashboard;

  void select(AppDestination destination) => state = destination;
}

final currentDestinationProvider =
    NotifierProvider<CurrentDestination, AppDestination>(
  CurrentDestination.new,
);
