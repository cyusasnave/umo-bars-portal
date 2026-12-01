import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/features/orders/application/orders_period.dart';
import 'package:umo_bars_portal/features/orders/application/sales_filters.dart';
import 'package:umo_bars_portal/features/orders/data/orders_models.dart';
import 'package:umo_bars_portal/features/orders/data/orders_repository.dart';

export 'package:umo_bars_portal/core/api/paged_controller.dart' show PagedState;

/// Rows per page (Canvas 3).
const kOrdersPageSize = 20;

/// The Orders tabs; [name] is the route's `?tab=` value.
enum OrdersTab {
  open,
  paid,
  closed;

  /// `?tab=`: open when missing or unknown.
  static OrdersTab parse(String? value) =>
      values.asNameMap()[value?.trim().toLowerCase()] ?? open;
}

/// What one tab lists: Orders' period, the shared search and, on Closed,
/// the filters. Value equality, as [PagedController] needs.
@immutable
class OrdersQuery {
  const OrdersQuery({
    this.period,
    this.search = '',
    this.filters = SalesFilters.none,
  });

  /// Null until T is known (the list waits on its skeleton).
  final Period? period;

  /// Trimmed; empty sends no search.
  final String search;

  /// Closed only; always [SalesFilters.none] on Open and Paid.
  final SalesFilters filters;

  OrdersQuery copyWith({String? search, SalesFilters? filters}) => OrdersQuery(
    period: period,
    search: search ?? this.search,
    filters: filters ?? this.filters,
  );

  /// Open and Paid: business dates, Today as `businessDateTo` = T only, so
  /// tabs and bills still waiting from earlier nights are listed.
  ListParams draftParams({int page = 1, int size = kOrdersPageSize}) {
    final params = ListParams(page: page, size: size, search: search);
    return period?.applyTo(params, businessDate: true, onlyToForToday: true) ??
        params;
  }

  /// Closed: both business dates on every period (Today = T to T), the
  /// search and the filters.
  ListParams salesParams({int page = 1, int size = kOrdersPageSize}) {
    final params = ListParams(
      page: page,
      size: size,
      search: search,
      filters: filters.toQuery(),
    );
    return period?.applyTo(params, businessDate: true) ?? params;
  }

  @override
  bool operator ==(Object other) =>
      other is OrdersQuery &&
      other.period == period &&
      other.search == search &&
      other.filters == filters;

  @override
  int get hashCode => Object.hash(period, search, filters);

  @override
  String toString() => 'OrdersQuery($period, "$search", ${filters.count})';
}

/// The search typed on Orders, shared by the three tabs: set it 300 ms
/// after typing stops; it is trimmed here. Dropped when Orders closes.
final ordersSearchProvider = NotifierProvider.autoDispose<OrdersSearch, String>(
  OrdersSearch.new,
);

class OrdersSearch extends Notifier<String> {
  @override
  String build() => '';

  void set(String text) {
    final trimmed = text.trim();
    if (trimmed != state) state = trimmed;
  }

  void clear() => set('');
}

/// Open tabs (ORDER_PLACED). See [DraftsController].
final openOrdersProvider =
    NotifierProvider.autoDispose<
      DraftsController,
      PagedState<SaleDraft, OrdersQuery>
    >(() => DraftsController(DraftStatus.open));

/// Paid bills (BILLED). See [DraftsController].
final paidOrdersProvider =
    NotifierProvider.autoDispose<
      DraftsController,
      PagedState<SaleDraft, OrdersQuery>
    >(() => DraftsController(DraftStatus.billed));

/// Closed sales. See [ClosedSalesController].
final closedSalesProvider =
    NotifierProvider.autoDispose<
      ClosedSalesController,
      PagedState<Sale, OrdersQuery>
    >(ClosedSalesController.new);

/// One draft tab's rows, 20 a page, for the active business and READ on
/// /orders. Follows [ordersPeriodProvider] and [ordersSearchProvider]: a
/// change keeps the rows dimmed until page 1 of the new query lands.
///
/// autoDispose: the screen keeps each tab it has shown alive while Orders
/// is open (e.g. `ref.listenManual` on the first visit), so switching back
/// shows its rows at once, and everything is dropped when Orders closes.
class DraftsController extends PagedController<SaleDraft, OrdersQuery> {
  DraftsController(this.status);

  final DraftStatus status;

  @override
  OrdersQuery get initialQuery => const OrdersQuery();

  @override
  Gate? get gate => OrdersGates.orders;

  @override
  OrdersQuery watchQuery(OrdersQuery query) => OrdersQuery(
    period: ref.watch(ordersPeriodProvider),
    search: ref.watch(ordersSearchProvider),
  );

  @override
  bool isReady(OrdersQuery query) => query.period != null;

  // T failed: the offline or error card instead of an endless skeleton, and
  // Try again or pull to refresh fetch T again first.
  @override
  Object? blockedBy(OrdersQuery query) => query.period == null
      ? ref.watch(businessDayProvider.select(settledBusinessDayError))
      : null;

  @override
  Future<void> prepare() => ref.read(businessDayProvider.notifier).refresh();

  @override
  Future<Paged<SaleDraft>> fetch(
    OrdersQuery query,
    int page,
    CancelToken cancelToken,
  ) => ref
      .read(ordersRepositoryProvider)
      .drafts(status, query.draftParams(page: page), cancelToken: cancelToken);

  @override
  Object? idOf(SaleDraft item) => item.id.isEmpty ? null : item.id;
}

/// The Closed tab's sales, as [DraftsController] but also following
/// [salesFiltersProvider].
class ClosedSalesController extends PagedController<Sale, OrdersQuery> {
  @override
  OrdersQuery get initialQuery => const OrdersQuery();

  @override
  Gate? get gate => OrdersGates.orders;

  @override
  OrdersQuery watchQuery(OrdersQuery query) => OrdersQuery(
    period: ref.watch(ordersPeriodProvider),
    search: ref.watch(ordersSearchProvider),
    filters: ref.watch(salesFiltersProvider),
  );

  @override
  bool isReady(OrdersQuery query) => query.period != null;

  @override
  Object? blockedBy(OrdersQuery query) => query.period == null
      ? ref.watch(businessDayProvider.select(settledBusinessDayError))
      : null;

  @override
  Future<void> prepare() => ref.read(businessDayProvider.notifier).refresh();

  @override
  Future<Paged<Sale>> fetch(
    OrdersQuery query,
    int page,
    CancelToken cancelToken,
  ) => ref
      .read(ordersRepositoryProvider)
      .sales(query.salesParams(page: page), cancelToken: cancelToken);

  @override
  Object? idOf(Sale item) => item.id.isEmpty ? null : item.id;

  /// The filter sheet's live "Show N sales": the sales matching [draft] with
  /// the current period and search (size=1). For `showFilterSheet(count:)`.
  Future<int> count(SalesFilters draft, CancelToken cancelToken) => ref
      .read(ordersRepositoryProvider)
      .salesCount(
        query.copyWith(filters: draft).salesParams(size: 1),
        cancelToken: cancelToken,
      );
}
