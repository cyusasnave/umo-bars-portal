import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/utils/session_period.dart';
import 'package:umo_bars_portal/features/reports/shared/data/loan_charges_data.dart';
import 'package:umo_bars_portal/features/reports/shared/data/reports_changed.dart';
import 'package:umo_bars_portal/features/reports/shared/data/reports_repository.dart';

export 'package:umo_bars_portal/core/api/paged_controller.dart' show PagedState;

/// Rows per page (Canvas 3 and 4).
const kChargedPageSize = 20;

/// Charged loans' text tabs; `?tab=reverted` opens [reverted].
enum ChargedTab {
  active,
  reverted;

  static ChargedTab parse(String? value) =>
      value?.trim().toLowerCase() == Routes.chargedTabReverted
      ? reverted
      : active;

  /// What the list sends as `reverted`.
  bool get isReverted => this == reverted;
}

/// What one tab lists. Both tabs share the period, the server and the
/// search; only [reverted] differs. Value equality, as [PagedController]
/// needs.
@immutable
class ChargedQuery {
  const ChargedQuery({
    this.period,
    this.search = '',
    this.seller,
    this.reverted = false,
  });

  /// Null until T is known.
  final Period? period;

  /// Trimmed; empty sends no search.
  final String search;

  /// The server's name (a contains match on the server); null for any.
  final String? seller;
  final bool reverted;

  bool get filtered => seller != null;

  bool get allTime => period == null || period!.isOpenEnded;

  /// `startDate` / `endDate` on the day the charge was made (none for All
  /// time) and the search; [seller] and [reverted] go beside it.
  ListParams params({int page = 1, int size = kChargedPageSize}) {
    final params = ListParams(page: page, size: size, search: search);
    return period?.applyTo(params) ?? params;
  }

  @override
  bool operator ==(Object other) =>
      other is ChargedQuery &&
      other.period == period &&
      other.search == search &&
      other.seller == seller &&
      other.reverted == reverted;

  @override
  int get hashCode => Object.hash(period, search, seller, reverted);
}

/// Charged loans' "Date charged": All time at first, kept per business for
/// the session.
final chargedPeriodProvider = screenPeriodProvider(ReportPeriods.chargedLoans);

/// The search shared by both tabs, set 300 ms after typing stops; trimmed
/// here. Dropped when Charged loans closes.
class ChargedSearch extends Notifier<String> {
  @override
  String build() => '';

  void set(String text) {
    final trimmed = text.trim();
    if (trimmed != state) state = trimmed;
  }

  void clear() => set('');
}

final chargedSearchProvider =
    NotifierProvider.autoDispose<ChargedSearch, String>(ChargedSearch.new);

/// The server filter shared by both tabs. Cleared by a business switch
/// (servers differ per business) and when Charged loans closes.
class ChargedSeller extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(activeBusinessIdProvider);
    return null;
  }

  void set(String? name) {
    final trimmed = name?.trim();
    state = trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}

final chargedSellerProvider =
    NotifierProvider.autoDispose<ChargedSeller, String?>(ChargedSeller.new);

/// One tab's charges, 20 a page, with READ on /reports/client-loans. Follows
/// the period, the server and the search (rows dimmed until page 1 of the
/// new query lands) and reloads quietly after
/// `reportsChanged(chargedLoans)`. `metadata.totalCharged` follows the tab.
final chargedListProvider = NotifierProvider.autoDispose
    .family<
      ChargedListController,
      PagedState<LoanCharge, ChargedQuery>,
      ChargedTab
    >(ChargedListController.new);

class ChargedListController extends PagedController<LoanCharge, ChargedQuery> {
  ChargedListController(this.tab);

  final ChargedTab tab;

  @override
  ChargedQuery get initialQuery => ChargedQuery(reverted: tab.isReverted);

  @override
  Gate? get gate => ReportsGates.chargedLoans;

  @override
  ChargedQuery watchQuery(ChargedQuery query) {
    ref.listen(reportsChangedProvider(ReportTopic.chargedLoans), (
      previous,
      next,
    ) {
      if (previous != next) scheduleMicrotask(() => unawaited(_quietRefresh()));
    });
    return ChargedQuery(
      period: ref.watch(chargedPeriodProvider),
      search: ref.watch(chargedSearchProvider),
      seller: ref.watch(chargedSellerProvider),
      reverted: tab.isReverted,
    );
  }

  Future<void> _quietRefresh() => ref.mounted ? refresh() : Future.value();

  @override
  bool isReady(ChargedQuery query) => query.period != null;

  @override
  Object? blockedBy(ChargedQuery query) => query.period == null
      ? ref.watch(businessDayProvider.select(settledBusinessDayError))
      : null;

  @override
  Future<void> prepare() => ref.read(businessDayProvider.notifier).refresh();

  @override
  Future<Paged<LoanCharge>> fetch(
    ChargedQuery query,
    int page,
    CancelToken cancelToken,
  ) => fetchCharges(ref.read(reportsRepositoryProvider), query, page: page)(
    cancelToken,
  );

  @override
  Object? idOf(LoanCharge item) => item.id.isEmpty ? null : item.id;
}

/// Page [page] of [query] ([size] rows), for the list and the export.
Future<Paged<LoanCharge>> Function(CancelToken cancelToken) fetchCharges(
  ReportsRepository repository,
  ChargedQuery query, {
  int page = 1,
  int size = kChargedPageSize,
}) =>
    (cancelToken) => repository.loanCharges(
      query.params(page: page, size: size),
      seller: query.seller,
      reverted: query.reverted,
      cancelToken: cancelToken,
    );
