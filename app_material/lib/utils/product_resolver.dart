import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/lenses_provider.dart';
import '../providers/async_value_x.dart';

/// Finds a catalogue lens exactly matching the draft, or creates one.
Future<String> resolveLensId(WidgetRef ref, LensDraft d) async {
  for (final l in ref.read(lensesProvider).dataOrEmpty) {
    if (l.brandName == d.brandName &&
        l.modelCode == d.modelCode &&
        l.lensType == d.lensType &&
        l.lensMaterial == d.lensMaterial &&
        l.lensCoating == d.lensCoating &&
        l.lensIndex == d.lensIndex &&
        l.mrp == d.mrp &&
        l.offerPrice == d.offerPrice &&
        l.description == d.description) {
      return l.id;
    }
  }
  final created = await ref.read(lensRepositoryProvider).create(d);
  ref.invalidate(lensesProvider);
  return created.id;
}
