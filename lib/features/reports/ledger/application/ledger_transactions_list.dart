import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/session_period.dart';
import 'package:umo_bars_portal/features/reports/ledger/application/ledger_query.dart';
import 'package:umo_bars_portal/features/reports/ledger/data/ledger_data.dart';
import 'package:umo_bars_portal/features/reports/shared/data/reports_repository.dart';

export 'package:umo_bars_portal/core/api/paged_controller.dart' show PagedState;

/// Which ledger's transactions, and the business the screen was opened in:
/// the server checks no ownership, so another business's screen fetches
/// nothing.
typedef LedgerTransactionsArgs = ({String ledgerId, String? businessId});

/// The transactions' own period (critic 8, 32): All time at first, one for
/// every ledger, never the general ledger's.
final ledgerTransactionsPeriodProvider = screenPeriodProvider(
  ReportPeriods.ledgerTransactions,
);

final ledgerTransactionsSearchProvider = NotifierProvider.autoDispose
    .family<LedgerSearchFor, String, String>(LedgerSearchFor.new);

final ledgerTransactionsFiltersProvider = NotifierProvider.autoDispose
    .family<LedgerFiltersFor, LedgerFilters, String>(LedgerFiltersFor.new);

/// One ledger's transactions, 20 rows a page, oldest first, for READ on the
/// general ledger's alias. Rows repeat across page edges and are kept once
/// (`transaction_id|item_id`); the list ends on an empty page or the last
/// one. Page 1's metadata carries the four totals.
final ledgerTransactionsProvider = NotifierProvider.autoDispose
    .family<
      LedgerTransactionsController,
      PagedState<LedgerTransaction, LedgerQuery>,
      LedgerTransactionsArgs
    >(LedgerTransactionsController.new);

class LedgerTransactionsController
    extends PagedController<LedgerTransaction, LedgerQuery> {
  LedgerTransactionsController(this.args);

  final LedgerTransactionsArgs args;

  @override
  LedgerQuery get initialQuery => const LedgerQuery();

  @override
  Gate? get gate => ReportsGates.ledgerTransactions;

  @override
  LedgerQuery watchQuery(LedgerQuery query) => LedgerQuery(
    period: ref.watch(ledgerTransactionsPeriodProvider),
    search: ref.watch(ledgerTransactionsSearchProvider(args.ledgerId)),
    filters: ref.watch(ledgerTransactionsFiltersProvider(args.ledgerId)),
  );

  bool get _sameBusiness {
    final opened = args.businessId;
    return opened == null || ref.read(activeBusinessIdProvider) == opened;
  }

  @override
  bool isReady(LedgerQuery query) => query.period != null && _sameBusiness;

  @override
  Object? blockedBy(LedgerQuery query) => query.period == null
      ? ref.watch(businessDayProvider.select(settledBusinessDayError))
      : null;

  @override
  Future<void> prepare() => ref.read(businessDayProvider.notifier).refresh();

  @override
  Future<Paged<LedgerTransaction>> fetch(
    LedgerQuery query,
    int page,
    CancelToken cancelToken,
  ) => ref
      .read(reportsRepositoryProvider)
      .ledgerTransactions(
        args.ledgerId,
        query.params(page: page, size: kLedgerPageSize),
        cancelToken: cancelToken,
      );

  @override
  Object? idOf(LedgerTransaction item) => item.key;
}

/// The ledger's name for a transactions screen opened without one (a deep
/// link): GET /core/ledger/{id}. A 404 or 403 means the ledger is gone or
/// isn't this business's.
final ledgerNameProvider = FutureProvider.autoDispose.family<String?, String>((
  ref,
  ledgerId,
) async {
  ref.watch(activeBusinessIdProvider);
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  return ref
      .read(reportsRepositoryProvider)
      .ledgerName(ledgerId, cancelToken: cancel);
}, retry: noProviderRetry);
