import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/finance/finance_changed.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/utils/session_period.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_models.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_repository.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_requests.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';
import 'package:umo_bars_portal/features/finance/vouchers/application/voucher_filters.dart';

export 'package:umo_bars_portal/core/api/paged_controller.dart' show PagedState;

/// Rows per page (Canvas 5).
const kVouchersPageSize = 20;

/// What a voucher list shows. Value equality, as [PagedController] needs.
@immutable
class VoucherQuery {
  const VoucherQuery({
    this.period,
    this.search = '',
    this.filters = VoucherFilters.none,
  });

  /// Null until T is known.
  final Period? period;

  /// Trimmed; empty sends no search.
  final String search;
  final VoucherFilters filters;

  /// No period, search or filter narrows it: an empty page means the kind
  /// has no voucher at all.
  bool get isUnfiltered =>
      (period == null || period!.isOpenEnded) &&
      search.isEmpty &&
      filters.isEmpty;

  VoucherQuery copyWith({VoucherFilters? filters}) => VoucherQuery(
    period: period,
    search: search,
    filters: filters ?? this.filters,
  );

  /// The portal's query: page, size, search, the period's voucher dates
  /// (none for All) and the two filters by name.
  ListParams params({int page = 1, int size = kVouchersPageSize}) {
    final range = period;
    return voucherListParams(
      page: page,
      size: size,
      search: search,
      from: range == null || range.isOpenEnded ? null : range.from,
      to: range == null || range.isOpenEnded ? null : range.to,
      ledger: filters.ledger,
      account: filters.account,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is VoucherQuery &&
      other.period == period &&
      other.search == search &&
      other.filters == filters;

  @override
  int get hashCode => Object.hash(period, search, filters);
}

/// A kind's search, set 300 ms after typing stops; trimmed here. Dropped
/// when its list closes.
final voucherSearchProvider = NotifierProvider.autoDispose
    .family<VoucherSearch, String, VoucherKind>(VoucherSearch.new);

class VoucherSearch extends Notifier<String> {
  VoucherSearch(this.kind);

  final VoucherKind kind;

  @override
  String build() => '';

  void set(String text) {
    final trimmed = text.trim();
    if (trimmed != state) state = trimmed;
  }

  void clear() => set('');
}

/// A kind's rows, 20 a page, newest saved first, with READ on its alias.
/// Follows the period, the search and the filters (rows dimmed until page 1
/// of the new query lands) and reloads page 1 quietly after
/// `financeChanged(kind.topic)`.
final voucherListProvider = NotifierProvider.autoDispose
    .family<
      VoucherListController,
      PagedState<Voucher, VoucherQuery>,
      VoucherKind
    >(VoucherListController.new);

class VoucherListController extends PagedController<Voucher, VoucherQuery> {
  VoucherListController(this.kind);

  final VoucherKind kind;

  @override
  VoucherQuery get initialQuery => const VoucherQuery();

  @override
  Gate? get gate => kind.gates.read;

  @override
  VoucherQuery watchQuery(VoucherQuery query) {
    ref.listen(financeChangedProvider(kind.topic), (previous, next) {
      if (previous != next) {
        scheduleMicrotask(() {
          if (ref.mounted) unawaited(refresh());
        });
      }
    });
    return VoucherQuery(
      // All by default (owner, 2/12), kept per business for the session.
      period: ref.watch(screenPeriodProvider(kind.period)),
      search: ref.watch(voucherSearchProvider(kind)),
      filters: ref.watch(voucherFiltersProvider(kind)),
    );
  }

  @override
  bool isReady(VoucherQuery query) => query.period != null;

  @override
  Object? blockedBy(VoucherQuery query) => query.period == null
      ? ref.watch(businessDayProvider.select(settledBusinessDayError))
      : null;

  @override
  Future<void> prepare() => ref.read(businessDayProvider.notifier).refresh();

  @override
  Future<Paged<Voucher>> fetch(
    VoucherQuery query,
    int page,
    CancelToken cancelToken,
  ) => ref
      .read(voucherRepositoryProvider)
      .list(kind, query.params(page: page), cancelToken: cancelToken);

  @override
  Object? idOf(Voucher item) => item.id.isEmpty ? null : item.id;

  /// The filter sheet's live "Show N payments": [draft] with the current
  /// period and search (size=1).
  Future<int> count(VoucherFilters draft, CancelToken cancelToken) => ref
      .read(voucherRepositoryProvider)
      .count(
        kind,
        query.copyWith(filters: draft).params(size: 1),
        cancelToken: cancelToken,
      );
}
