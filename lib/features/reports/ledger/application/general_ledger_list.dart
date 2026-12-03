import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/utils/session_period.dart';
import 'package:umo_bars_portal/features/reports/ledger/application/ledger_query.dart';
import 'package:umo_bars_portal/features/reports/ledger/data/ledger_data.dart';
import 'package:umo_bars_portal/features/reports/shared/data/reports_repository.dart';

export 'package:umo_bars_portal/core/api/paged_controller.dart' show PagedState;

/// The general ledger's period: All time for a business opened the first
/// time, kept per business for the session.
final generalLedgerPeriodProvider = screenPeriodProvider(
  ReportPeriods.generalLedger,
);

final generalLedgerSearchProvider =
    NotifierProvider.autoDispose<LedgerSearch, String>(LedgerSearch.new);

final generalLedgerFiltersProvider =
    NotifierProvider.autoDispose<LedgerFiltersNotifier, LedgerFilters>(
      LedgerFiltersNotifier.new,
    );

/// The general ledger, 20 ledgers a page, for the active business and READ
/// on the general ledger's alias. Follows the period, the search and the
/// filters (rows dimmed until page 1 of the new query lands).
final generalLedgerProvider =
    NotifierProvider.autoDispose<
      GeneralLedgerController,
      PagedState<LedgerRow, LedgerQuery>
    >(GeneralLedgerController.new);

class GeneralLedgerController extends PagedController<LedgerRow, LedgerQuery> {
  @override
  LedgerQuery get initialQuery => const LedgerQuery();

  @override
  Gate? get gate => ReportsGates.generalLedger;

  @override
  LedgerQuery watchQuery(LedgerQuery query) => LedgerQuery(
    period: ref.watch(generalLedgerPeriodProvider),
    search: ref.watch(generalLedgerSearchProvider),
    filters: ref.watch(generalLedgerFiltersProvider),
  );

  @override
  bool isReady(LedgerQuery query) => query.period != null;

  @override
  Object? blockedBy(LedgerQuery query) => query.period == null
      ? ref.watch(businessDayProvider.select(settledBusinessDayError))
      : null;

  @override
  Future<void> prepare() => ref.read(businessDayProvider.notifier).refresh();

  @override
  Future<Paged<LedgerRow>> fetch(
    LedgerQuery query,
    int page,
    CancelToken cancelToken,
  ) => ref
      .read(reportsRepositoryProvider)
      .generalLedger(
        query.params(page: page, size: kLedgerPageSize),
        cancelToken: cancelToken,
      );

  @override
  Object? idOf(LedgerRow item) => item.id.isEmpty ? null : item.id;
}
