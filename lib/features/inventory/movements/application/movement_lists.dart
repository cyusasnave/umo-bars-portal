import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/utils/session_period.dart';
import 'package:umo_bars_portal/features/inventory/movements/data/movement_models.dart';
import 'package:umo_bars_portal/features/inventory/movements/data/movement_requests.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/inventory_changed.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/movement_kind.dart';

export 'package:umo_bars_portal/core/api/paged_controller.dart' show PagedState;

/// Rows per page (M3).
const kMovementsPageSize = 20;

/// A movement list's own period (Today, Yesterday, This week, This month or
/// a custom range; This week first), kept for the session per user,
/// business and kind (critic 8). Null until T is known.
ScreenPeriodNotifierProvider movementPeriodProvider(MovementKind kind) =>
    screenPeriodProvider(InventoryPeriods.movement(kind.path));

typedef ScreenPeriodNotifierProvider =
    NotifierProvider<ScreenPeriodNotifier, Period?>;

/// What one list shows. Value equality, as [PagedController] needs.
@immutable
class MovementQuery {
  const MovementQuery({this.period, this.search = ''});

  /// Null until T is known (the list waits on its skeleton).
  final Period? period;

  /// Trimmed; empty sends no search.
  final String search;

  ListParams params({int page = 1, int size = kMovementsPageSize}) {
    final params = ListParams(page: page, size: size, search: search);
    return period?.applyTo(params) ?? params;
  }

  MovementQuery copyWith({Period? period, String? search}) => MovementQuery(
    period: period ?? this.period,
    search: search ?? this.search,
  );

  @override
  bool operator ==(Object other) =>
      other is MovementQuery &&
      other.period == period &&
      other.search == search;

  @override
  int get hashCode => Object.hash(period, search);
}

/// One movement list's rows, 20 a page, for the active business and READ on
/// the kind's alias. Follows [movementPeriodProvider] (rows dimmed until
/// page 1 of the new period lands); the search comes in through
/// `setQuery`. A bump of `inventoryChanged(kind)` (a save or delete,
/// here or in a form over the list) reloads page 1 with the rows kept at
/// full strength.
///
/// ```dart
/// final state = ref.watch(movementListProvider(kind));
/// ref.read(movementListProvider(kind).notifier)
///     .updateQuery((q) => q.copyWith(search: text));
/// ```
final movementListProvider = NotifierProvider.autoDispose
    .family<
      MovementListController,
      PagedState<StockMovement, MovementQuery>,
      MovementKind
    >(MovementListController.new);

class MovementListController
    extends PagedController<StockMovement, MovementQuery> {
  MovementListController(this.kind);

  final MovementKind kind;

  @override
  PagedState<StockMovement, MovementQuery> build() {
    ref.listen(inventoryChangedProvider(InventoryTopic.movement(kind)), (
      previous,
      next,
    ) {
      if (previous == next) return;
      scheduleMicrotask(() {
        if (ref.mounted) unawaited(refresh());
      });
    });
    return super.build();
  }

  @override
  MovementQuery get initialQuery => const MovementQuery();

  @override
  Gate? get gate => kind.gates.read;

  @override
  MovementQuery watchQuery(MovementQuery query) => MovementQuery(
    period: ref.watch(movementPeriodProvider(kind)),
    search: query.search,
  );

  @override
  bool isReady(MovementQuery query) => query.period != null;

  // T failed: the offline or error card instead of an endless skeleton.
  @override
  Object? blockedBy(MovementQuery query) => query.period == null
      ? ref.watch(businessDayProvider.select(settledBusinessDayError))
      : null;

  @override
  Future<void> prepare() => ref.read(businessDayProvider.notifier).refresh();

  @override
  Future<Paged<StockMovement>> fetch(
    MovementQuery query,
    int page,
    CancelToken cancelToken,
  ) => ref
      .read(movementRepositoryProvider)
      .list(kind, query.params(page: page), cancelToken: cancelToken);

  @override
  Object? idOf(StockMovement item) => item.id.isEmpty ? null : item.id;
}
