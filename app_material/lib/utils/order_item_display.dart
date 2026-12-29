import 'package:engine/engine.dart';

/// Display name for an order line: the embedded snapshot when
/// present, else the catalogue lens match, else the raw product id.
/// Shared by the order preview and the wizard summary.
String orderItemDisplayName(OrderItem item, List<Lens> lenses) {
  if (item.productType == OrderItemType.frame) {
    final f = item.frame;
    return f == null ? 'Frame' : '${f.brandName} ${f.modelCode}';
  }
  final snapshot = item.lens;
  if (snapshot != null) {
    return '${snapshot.brandName} ${snapshot.modelCode}';
  }
  for (final l in lenses) {
    if (l.id == item.productId) {
      return '${l.brandName} ${l.modelCode}';
    }
  }
  return item.productId ?? 'Lens';
}
