import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/features/home/application/out_of_stock.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/movement_kind.dart';

/// What an inventory write changed. Forms and commands bump topics; lists
/// watch theirs, so no feature imports another's providers (critic 57).
enum InventoryTopic {
  products,
  purchases,
  drafts,
  suppliers,
  returns,
  stockAdjustments,
  damages,
  losses,
  samples;

  static InventoryTopic movement(MovementKind kind) => switch (kind) {
    MovementKind.count => InventoryTopic.stockAdjustments,
    MovementKind.damage => InventoryTopic.damages,
    MovementKind.lost => InventoryTopic.losses,
    MovementKind.sample => InventoryTopic.samples,
  };
}

/// A counter per topic that only goes up. A list puts
/// `ref.watch(inventoryChangedProvider(InventoryTopic.purchases))` in its
/// provider's build (or a listener that refreshes it), so a bump reloads it.
final inventoryChangedProvider =
    NotifierProvider.family<InventoryChangedNotifier, int, InventoryTopic>(
      InventoryChangedNotifier.new,
    );

class InventoryChangedNotifier extends Notifier<int> {
  InventoryChangedNotifier(this.topic);

  final InventoryTopic topic;

  @override
  int build() => 0;

  void bump() => state++;
}

void _bump(
  void Function(InventoryTopic topic) bumpOne,
  void Function() bell,
  Iterable<InventoryTopic> topics,
  bool stockMoved,
) {
  for (final topic in topics.toSet()) {
    bumpOne(topic);
  }
  if (stockMoved) bell();
}

/// After a write: `ref.inventoryChanged({InventoryTopic.purchases,
/// InventoryTopic.products}, stockMoved: true)`. [stockMoved] also refreshes
/// Home's out-of-stock bell (purchases saved, completed, edited, deleted or
/// discarded; opening stock; movements and returns saved or deleted; a
/// product deleted).
extension InventoryChangedRefX on Ref {
  void inventoryChanged(
    Iterable<InventoryTopic> topics, {
    bool stockMoved = false,
  }) => _bump(
    (t) => read(inventoryChangedProvider(t).notifier).bump(),
    invalidateOutOfStock,
    topics,
    stockMoved,
  );
}

extension InventoryChangedWidgetRefX on WidgetRef {
  void inventoryChanged(
    Iterable<InventoryTopic> topics, {
    bool stockMoved = false,
  }) => _bump(
    (t) => read(inventoryChangedProvider(t).notifier).bump(),
    invalidateOutOfStock,
    topics,
    stockMoved,
  );
}
