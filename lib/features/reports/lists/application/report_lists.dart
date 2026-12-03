import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/count.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/utils/session_period.dart';
import 'package:umo_bars_portal/features/reports/lists/data/business_loans_data.dart';
import 'package:umo_bars_portal/features/reports/lists/data/inventory_report_data.dart';
import 'package:umo_bars_portal/features/reports/shared/data/client_loans_data.dart';
import 'package:umo_bars_portal/features/reports/shared/data/reports_changed.dart';
import 'package:umo_bars_portal/features/reports/shared/data/reports_repository.dart';

export 'package:umo_bars_portal/core/api/paged_controller.dart' show PagedState;

/// Rows per page (as M3/M4).
const kReportPageSize = 20;

/// What a report list shows: its period (null until T is known), the
/// trimmed search and its one filter (a product name, a year, a server
/// name; null for any). Value equality, as [PagedController] needs.
@immutable
class ReportQuery<F> {
  const ReportQuery({this.period, this.search = '', this.filter});

  final Period? period;
  final String search;
  final F? filter;

  bool get isAllTime => period?.isOpenEnded ?? true;

  /// Page [page] with the period's `startDate` / `endDate` (none for All
  /// time) and [filters].
  ListParams params({
    int page = 1,
    int size = kReportPageSize,
    Map<String, Object?> filters = const {},
  }) {
    final params = ListParams(
      page: page,
      size: size,
      search: search,
      filters: filters,
    );
    return period?.applyTo(params) ?? params;
  }

  ReportQuery<F> withPeriod(Period? period) =>
      ReportQuery(period: period, search: search, filter: filter);

  ReportQuery<F> withSearch(String search) =>
      ReportQuery(period: period, search: search.trim(), filter: filter);

  ReportQuery<F> withFilter(F? filter) =>
      ReportQuery(period: period, search: search, filter: filter);

  @override
  bool operator ==(Object other) =>
      other is ReportQuery<F> &&
      other.period == period &&
      other.search == search &&
      other.filter == filter;

  @override
  int get hashCode => Object.hash(period, search, filter);
}

/// One Canvas 6 report list: 20 rows a page for the active business and
/// READ on its alias ([gate]), its period from [periodScope] (kept for the
/// session, starting on All time; a new period dims the rows until page 1
/// lands), the search and filter set through [setSearch] / [setFilter].
/// A business switch clears the search and the filter (names belong to the
/// old business) and keeps the period.
abstract class ReportListController<T, F>
    extends PagedController<T, ReportQuery<F>> {
  PeriodScope get periodScope;

  String? _business;

  /// Page [page] of [query], [size] rows.
  Future<Paged<T>> page(
    ReportQuery<F> query,
    int page,
    int size,
    CancelToken cancelToken,
  );

  /// `totalElements` of [query] with [filter] in place of its own (size=1):
  /// the filter sheet's "Show N …".
  Future<int> countWith(
    ReportQuery<F> query,
    F? filter,
    CancelToken cancelToken,
  );

  @override
  ReportQuery<F> get initialQuery => ReportQuery<F>();

  @override
  ReportQuery<F> watchQuery(ReportQuery<F> query) {
    final business = ref.watch(activeBusinessIdProvider);
    var next = query;
    if (business != null) {
      if (_business != null && business != _business) {
        next = ReportQuery<F>(period: query.period);
      }
      _business = business;
    }
    return next.withPeriod(ref.watch(screenPeriodProvider(periodScope)));
  }

  @override
  bool isReady(ReportQuery<F> query) => query.period != null;

  // T failed: the offline or error card instead of an endless skeleton.
  @override
  Object? blockedBy(ReportQuery<F> query) => query.period == null
      ? ref.watch(businessDayProvider.select(settledBusinessDayError))
      : null;

  @override
  Future<void> prepare() => ref.read(businessDayProvider.notifier).refresh();

  @override
  Future<Paged<T>> fetch(
    ReportQuery<F> query,
    int page,
    CancelToken cancelToken,
  ) => this.page(query, page, kReportPageSize, cancelToken);

  void setSearch(String search) => updateQuery((q) => q.withSearch(search));

  void setFilter(F? filter) => updateQuery((q) => q.withFilter(filter));

  /// Client loans' "Clear search and filter" (the period stays).
  void clearSearchAndFilter() =>
      updateQuery((q) => ReportQuery<F>(period: q.period));

  /// The filter sheet's count for [draft] with the list's period and search.
  Future<int> count(F? draft, CancelToken cancelToken) =>
      countWith(query, draft, cancelToken);

  /// Every page of the query on screen, for an export.
  Future<Paged<T>> Function(int page, int size, CancelToken cancelToken)
  exportPages() {
    final query = this.query;
    return (page, size, cancel) => this.page(query, page, size, cancel);
  }

  ReportsRepository get _repo => ref.read(reportsRepositoryProvider);
}

/// Inventory report (GET /core/report/inventory), filtered by one product
/// name.
final inventoryReportProvider =
    NotifierProvider.autoDispose<
      InventoryReportController,
      PagedState<InventoryMovement, ReportQuery<String>>
    >(InventoryReportController.new);

class InventoryReportController
    extends ReportListController<InventoryMovement, String> {
  @override
  PeriodScope get periodScope => ReportPeriods.inventory;

  @override
  Gate? get gate => ReportsGates.inventoryReport;

  @override
  Future<Paged<InventoryMovement>> page(
    ReportQuery<String> query,
    int page,
    int size,
    CancelToken cancelToken,
  ) => _repo.get(
    () => InventoryReportRequest(
      params: query.params(page: page, size: size),
      productName: query.filter,
      cancelToken: cancelToken,
    ),
  );

  @override
  Future<int> countWith(
    ReportQuery<String> query,
    String? filter,
    CancelToken cancelToken,
  ) => _repo.get(
    () => CountRequest(
      InventoryReportRequest.inventoryReportPath,
      query.params(filters: productNameFilter(filter)),
      cancelToken: cancelToken,
    ),
  );

  @override
  Object? idOf(InventoryMovement item) => item.id.isEmpty ? null : item.id;
}

/// Business loans (GET /core/report/accounts-payable), filtered by year.
final businessLoansProvider =
    NotifierProvider.autoDispose<
      BusinessLoansController,
      PagedState<BusinessLoan, ReportQuery<int>>
    >(BusinessLoansController.new);

class BusinessLoansController extends ReportListController<BusinessLoan, int> {
  @override
  PeriodScope get periodScope => ReportPeriods.businessLoans;

  @override
  Gate? get gate => ReportsGates.businessLoans;

  @override
  Future<Paged<BusinessLoan>> page(
    ReportQuery<int> query,
    int page,
    int size,
    CancelToken cancelToken,
  ) => _repo.get(
    () => BusinessLoansRequest(
      params: query.params(page: page, size: size),
      year: query.filter,
      cancelToken: cancelToken,
    ),
  );

  @override
  Future<int> countWith(
    ReportQuery<int> query,
    int? filter,
    CancelToken cancelToken,
  ) => _repo.get(
    () => CountRequest(
      BusinessLoansRequest.businessLoansPath,
      query.params(filters: yearFilter(filter)),
      cancelToken: cancelToken,
    ),
  );

  @override
  Object? idOf(BusinessLoan item) => item.id;
}

/// Client loans (GET /core/report/accounts-receivable), filtered by server
/// name. A charge or a revert elsewhere (`reportsChanged(clientLoans)`)
/// reloads page 1 with the rows kept at full strength.
final clientLoansProvider =
    NotifierProvider.autoDispose<
      ClientLoansController,
      PagedState<ClientLoans, ReportQuery<String>>
    >(ClientLoansController.new);

class ClientLoansController extends ReportListController<ClientLoans, String> {
  @override
  PagedState<ClientLoans, ReportQuery<String>> build() {
    ref.listen(reportsChangedProvider(ReportTopic.clientLoans), (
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
  PeriodScope get periodScope => ReportPeriods.clientLoans;

  @override
  Gate? get gate => ReportsGates.clientLoans;

  @override
  Future<Paged<ClientLoans>> page(
    ReportQuery<String> query,
    int page,
    int size,
    CancelToken cancelToken,
  ) => _repo.clientLoans(
    query.params(page: page, size: size),
    seller: query.filter,
    cancelToken: cancelToken,
  );

  @override
  Future<int> countWith(
    ReportQuery<String> query,
    String? filter,
    CancelToken cancelToken,
  ) => _repo.clientLoansCount(
    query.params(),
    seller: filter,
    cancelToken: cancelToken,
  );

  @override
  Object? idOf(ClientLoans item) =>
      item.clientId.isEmpty ? null : item.clientId;
}
