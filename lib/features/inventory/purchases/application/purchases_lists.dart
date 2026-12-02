import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/count.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/utils/session_period.dart';
import 'package:umo_bars_portal/features/inventory/purchases/application/purchase_filters.dart';
import 'package:umo_bars_portal/features/inventory/purchases/data/drafts_requests.dart';
import 'package:umo_bars_portal/features/inventory/purchases/data/purchases_requests.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/inventory_changed.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/purchase_models.dart';

export 'package:umo_bars_portal/core/api/paged_controller.dart' show PagedState;

/// Rows per page (Canvas 3 and 4).
const kPurchasesPageSize = 20;

/// The Purchases screen's tabs; `?tab=pending` opens [pending].
enum PurchasesTab {
  purchases,
  pending;

  static PurchasesTab parse(String? value) =>
      value?.trim().toLowerCase() == 'pending' ? pending : purchases;
}

/// What the Purchases tab lists. Value equality, as [PagedController]
/// needs.
@immutable
class PurchasesQuery {
  const PurchasesQuery({
    this.period,
    this.search = '',
    this.filters = PurchaseFilters.none,
  });

  /// Null until T is known.
  final Period? period;

  /// Trimmed; empty sends no search.
  final String search;
  final PurchaseFilters filters;

  PurchasesQuery copyWith({PurchaseFilters? filters}) => PurchasesQuery(
    period: period,
    search: search,
    filters: filters ?? this.filters,
  );

  /// `startDate` / `endDate` on the voucher date (none for All), the search
  /// and the filters.
  ListParams params({int page = 1, int size = kPurchasesPageSize}) {
    final params = ListParams(
      page: page,
      size: size,
      search: search,
      filters: filters.toQuery(),
    );
    return period?.applyTo(params) ?? params;
  }

  @override
  bool operator ==(Object other) =>
      other is PurchasesQuery &&
      other.period == period &&
      other.search == search &&
      other.filters == filters;

  @override
  int get hashCode => Object.hash(period, search, filters);
}

/// What the Pending from app tab lists: its own period ("Received between",
/// All by default) and search.
@immutable
class PendingQuery {
  const PendingQuery({this.period, this.search = ''});

  final Period? period;
  final String search;

  /// `startDate` / `endDate` on the received date, and the search.
  ListParams params({int page = 1, int size = kPurchasesPageSize}) {
    final params = ListParams(page: page, size: size, search: search);
    return period?.applyTo(params) ?? params;
  }

  @override
  bool operator ==(Object other) =>
      other is PendingQuery && other.period == period && other.search == search;

  @override
  int get hashCode => Object.hash(period, search);
}

/// The Purchases tab's period: This week for a business opened the first
/// time, kept per business for the session. Null until T is known.
final purchasesPeriodProvider = screenPeriodProvider(
  InventoryPeriods.purchases,
);

/// The Pending tab's "Received between": All by default.
final pendingPeriodProvider = screenPeriodProvider(InventoryPeriods.pending);

/// A tab's search, set 300 ms after typing stops; trimmed here. Dropped when
/// Purchases closes.
class PurchasesSearch extends Notifier<String> {
  @override
  String build() => '';

  void set(String text) {
    final trimmed = text.trim();
    if (trimmed != state) state = trimmed;
  }

  void clear() => set('');
}

final purchasesSearchProvider =
    NotifierProvider.autoDispose<PurchasesSearch, String>(PurchasesSearch.new);

final pendingSearchProvider =
    NotifierProvider.autoDispose<PurchasesSearch, String>(PurchasesSearch.new);

/// Reloads page 1 quietly (rows stay at full strength) whenever [topic] is
/// bumped by a write elsewhere.
void _refreshOn(
  Ref ref,
  InventoryTopic topic,
  Future<void> Function() refresh,
) {
  ref.listen(inventoryChangedProvider(topic), (previous, next) {
    if (previous != next) scheduleMicrotask(() => unawaited(refresh()));
  });
}

/// The Purchases tab's rows, 20 a page, with READ on /inventory/purchases.
/// Follows the period, the search and the filters (rows dimmed until page 1
/// of the new query lands) and reloads after `inventoryChanged(purchases)`.
final purchasesListProvider =
    NotifierProvider.autoDispose<
      PurchasesListController,
      PagedState<Purchase, PurchasesQuery>
    >(PurchasesListController.new);

class PurchasesListController
    extends PagedController<Purchase, PurchasesQuery> {
  @override
  PurchasesQuery get initialQuery => const PurchasesQuery();

  @override
  Gate? get gate => InventoryGates.purchases;

  @override
  PurchasesQuery watchQuery(PurchasesQuery query) {
    _refreshOn(ref, InventoryTopic.purchases, _quietRefresh);
    return PurchasesQuery(
      period: ref.watch(purchasesPeriodProvider),
      search: ref.watch(purchasesSearchProvider),
      filters: ref.watch(purchaseFiltersProvider),
    );
  }

  Future<void> _quietRefresh() => ref.mounted ? refresh() : Future.value();

  @override
  bool isReady(PurchasesQuery query) => query.period != null;

  @override
  Object? blockedBy(PurchasesQuery query) => query.period == null
      ? ref.watch(businessDayProvider.select(settledBusinessDayError))
      : null;

  @override
  Future<void> prepare() => ref.read(businessDayProvider.notifier).refresh();

  @override
  Future<Paged<Purchase>> fetch(
    PurchasesQuery query,
    int page,
    CancelToken cancelToken,
  ) => ref
      .read(purchasesRepositoryProvider)
      .purchases(query.params(page: page), cancelToken: cancelToken);

  @override
  Object? idOf(Purchase item) => item.id.isEmpty ? null : item.id;

  /// The filter sheet's live "Show N purchases": [draft] with the current
  /// period and search (size=1).
  Future<int> count(PurchaseFilters draft, CancelToken cancelToken) => ref
      .read(purchasesRepositoryProvider)
      .count(
        query.copyWith(filters: draft).params(size: 1),
        cancelToken: cancelToken,
      );
}

/// The Pending from app tab's rows (PENDING drafts), 20 a page. Reloads
/// after `inventoryChanged(drafts)`.
final pendingListProvider =
    NotifierProvider.autoDispose<
      PendingListController,
      PagedState<PurchaseDraft, PendingQuery>
    >(PendingListController.new);

class PendingListController
    extends PagedController<PurchaseDraft, PendingQuery> {
  @override
  PendingQuery get initialQuery => const PendingQuery();

  @override
  Gate? get gate => InventoryGates.purchases;

  @override
  PendingQuery watchQuery(PendingQuery query) {
    _refreshOn(ref, InventoryTopic.drafts, _quietRefresh);
    return PendingQuery(
      period: ref.watch(pendingPeriodProvider),
      search: ref.watch(pendingSearchProvider),
    );
  }

  Future<void> _quietRefresh() => ref.mounted ? refresh() : Future.value();

  @override
  bool isReady(PendingQuery query) => query.period != null;

  @override
  Object? blockedBy(PendingQuery query) => query.period == null
      ? ref.watch(businessDayProvider.select(settledBusinessDayError))
      : null;

  @override
  Future<void> prepare() => ref.read(businessDayProvider.notifier).refresh();

  @override
  Future<Paged<PurchaseDraft>> fetch(
    PendingQuery query,
    int page,
    CancelToken cancelToken,
  ) => ref
      .read(draftsRepositoryProvider)
      .drafts(query.params(page: page), cancelToken: cancelToken);

  @override
  Object? idOf(PurchaseDraft item) => item.id.isEmpty ? null : item.id;
}

/// Every pending purchase of the business (status only: no dates, no
/// search), as the portal counts it for the tab. Fetched only with READ on
/// /inventory/purchases; re-read after `inventoryChanged(drafts)` and on
/// `ref.invalidate` (pull to refresh).
final pendingCountProvider = FutureProvider.autoDispose<BusinessCount?>((
  ref,
) async {
  final businessId = ref.watch(activeBusinessIdProvider);
  final allowed = ref.watch(allowsProvider(InventoryGates.purchases)) ?? false;
  ref.watch(inventoryChangedProvider(InventoryTopic.drafts));
  if (businessId == null || !allowed) return null;
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  final count = await ref
      .read(draftsRepositoryProvider)
      .pendingCount(cancelToken: cancel);
  return (businessId: businessId, count: count);
}, retry: noProviderRetry);

/// The pending count for this business; null while unknown, failed, or for
/// another business. The last count stays while it reloads.
final pendingCountValueProvider = Provider.autoDispose<int?>((ref) {
  final businessId = ref.watch(activeBusinessIdProvider);
  final value = ref.watch(pendingCountProvider);
  if (businessId == null || value.hasError) return null;
  final data = value.value;
  if (data == null || data.businessId != businessId) return null;
  return data.count;
});
