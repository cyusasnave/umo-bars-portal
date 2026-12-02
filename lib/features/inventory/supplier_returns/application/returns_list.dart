import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/utils/session_period.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/inventory_changed.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/data/return_models.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/data/return_requests.dart';

export 'package:umo_bars_portal/core/api/paged_controller.dart' show PagedState;

const kReturnsPageSize = 20;

/// Supplier returns' period: This week for a business opened the first
/// time, kept per business for the session.
final returnsPeriodProvider = screenPeriodProvider(
  InventoryPeriods.supplierReturns,
);

/// The notes search typed on Supplier returns, trimmed; dropped when the
/// screen closes.
final returnsSearchProvider =
    NotifierProvider.autoDispose<ReturnsSearch, String>(ReturnsSearch.new);

class ReturnsSearch extends Notifier<String> {
  @override
  String build() => '';

  void set(String text) {
    final trimmed = text.trim();
    if (trimmed != state) state = trimmed;
  }
}

/// The returns, 20 a page, for the active business and READ on
/// /inventory/supplier-returns. Follows the period and the search (rows
/// dimmed until page 1 of the new query lands) and reloads page 1 at full
/// strength when `inventoryChanged(returns)` is bumped.
final supplierReturnsProvider =
    NotifierProvider.autoDispose<
      SupplierReturnsController,
      PagedState<StockReturn, ReturnsQuery>
    >(SupplierReturnsController.new);

class SupplierReturnsController
    extends PagedController<StockReturn, ReturnsQuery> {
  @override
  ReturnsQuery get initialQuery => const ReturnsQuery();

  @override
  Gate? get gate => InventoryGates.supplierReturns;

  @override
  ReturnsQuery watchQuery(ReturnsQuery query) {
    ref.listen(inventoryChangedProvider(InventoryTopic.returns), (prev, next) {
      if (prev != next) scheduleMicrotask(_refreshIfMounted);
    });
    return ReturnsQuery(
      period: ref.watch(returnsPeriodProvider),
      search: ref.watch(returnsSearchProvider),
    );
  }

  void _refreshIfMounted() {
    if (ref.mounted) unawaited(refresh());
  }

  @override
  bool isReady(ReturnsQuery query) => query.period != null;

  @override
  Object? blockedBy(ReturnsQuery query) => query.period == null
      ? ref.watch(businessDayProvider.select(settledBusinessDayError))
      : null;

  @override
  Future<void> prepare() => ref.read(businessDayProvider.notifier).refresh();

  @override
  Future<Paged<StockReturn>> fetch(
    ReturnsQuery query,
    int page,
    CancelToken cancelToken,
  ) {
    final params = ListParams(
      page: page,
      size: kReturnsPageSize,
      search: query.search,
    );
    return ref
        .read(supplierReturnRepositoryProvider)
        .list(
          query.period?.applyTo(params) ?? params,
          cancelToken: cancelToken,
        );
  }

  @override
  Object? idOf(StockReturn item) => item.id.isEmpty ? null : item.id;
}
