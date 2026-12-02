import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/features/home/application/home_controller.dart';
import 'package:umo_bars_portal/features/home/data/home_models.dart';
import 'package:umo_bars_portal/features/home/data/home_repository.dart';

/// Home's out-of-stock button and its sheet: one paged list (10 a page,
/// de-duplicated by product and variant) for the active business, fetched
/// only with CREATE on /inventory/purchases.
///
/// Refresh it after anything that changes stock, as the portal does
/// (purchase created or completed, purchase drafts, supplier and sale
/// returns, stock adjustments, sale edits): `ref.invalidateOutOfStock()`.
/// Rows already shown and the badge stay up while page 1 reloads.
final outOfStockProvider =
    NotifierProvider.autoDispose<OutOfStockNotifier, OutOfStockState>(
      OutOfStockNotifier.new,
    );

/// The top bar's out-of-stock button: [hidden] without the scope (or while
/// it is checked), before the first count and at 0; [noBadge] when the count
/// failed (the sheet then shows the error); otherwise the count.
@immutable
class StockBell {
  const StockBell._(this.visible, this.count);

  const StockBell.count(int this.count) : visible = true;

  static const hidden = StockBell._(false, null);
  static const noBadge = StockBell._(true, null);

  final bool visible;

  /// `pagination.totalElements`; the badge prints "99+" above 99.
  final int? count;

  @override
  bool operator ==(Object other) =>
      other is StockBell && other.visible == visible && other.count == count;

  @override
  int get hashCode => Object.hash(visible, count);
}

@immutable
class OutOfStockState {
  const OutOfStockState({
    this.allowed = false,
    this.page,
    this.loading = false,
    this.error,
  });

  /// CREATE on /inventory/purchases is known to be granted.
  final bool allowed;

  /// Null until page 1 has arrived for this business.
  final PagedItems<StockAlert>? page;

  /// Page 1 is loading (first load or a refresh).
  final bool loading;

  /// The last page-1 failure; cleared once page 1 loads.
  final Object? error;

  List<StockAlert> get items => page?.items ?? const [];

  /// The "{n} products have run out." count.
  int? get total => page?.total;

  bool get hasMore => page?.hasMore ?? false;
  bool get loadingMore => page?.loadingMore ?? false;
  Object? get loadMoreError => page?.loadMoreError;

  /// Sheet states: skeleton rows, the error card (Try again →
  /// [OutOfStockNotifier.refresh]), the empty line, or the list.
  bool get showSkeleton => page == null && (loading || error == null);
  bool get showError => page == null && !loading && error != null;
  bool get isEmpty => page?.isEmpty ?? false;

  StockBell get bell {
    if (!allowed) return StockBell.hidden;
    if (error != null) return StockBell.noBadge;
    final count = page?.total ?? 0;
    return count > 0 ? StockBell.count(count) : StockBell.hidden;
  }
}

/// Just the button's state, so the top bar rebuilds only when it changes.
final outOfStockBellProvider = Provider.autoDispose<StockBell>(
  (ref) => ref.watch(outOfStockProvider.select((s) => s.bell)),
);

class OutOfStockNotifier extends Notifier<OutOfStockState> {
  String? _businessId;
  PagedItems<StockAlert>? _page;
  Object? _error;
  bool _loading = false;
  Future<void>? _firstPage;
  int _epoch = 0;

  @override
  OutOfStockState build() {
    final businessId = ref.watch(activeBusinessIdProvider);
    final allowed =
        ref.watch(allowsCreateProvider(HomeGates.purchase)) ?? false;
    final epoch = ++_epoch;
    if (businessId != _businessId) {
      _businessId = businessId;
      _page = null;
      _error = null;
    }
    _firstPage = null;
    _loading = false;
    if (businessId == null || !allowed) return const OutOfStockState();

    final page = _page;
    if (page != null && (page.loadingMore || page.loadMoreError != null)) {
      _page = PagedItems(
        items: page.items,
        nextPage: page.nextPage,
        hasMore: page.hasMore,
        total: page.total,
      );
    }
    final cancel = CancelToken();
    ref.onDispose(cancel.cancel);
    _loading = true;
    _firstPage = _loadFirst(epoch, cancel);
    return _compose();
  }

  /// Back to page 1 (pull to refresh, Try again, after a stock change).
  /// Completes when page 1 has loaded or failed; never throws.
  Future<void> refresh() {
    ref.invalidateSelf();
    // Reading the state runs build now, which starts page 1.
    state;
    return _firstPage ?? Future<void>.value();
  }

  /// The next page, when the list nears its end; also Retry on a failed
  /// page. Does nothing while page 1 loads or when there is no more.
  Future<void> loadMore() async {
    final page = _page;
    if (page == null || _loading || !page.hasMore || page.loadingMore) {
      return;
    }
    final epoch = _epoch;
    _page = page.loadingNext();
    state = _compose();
    try {
      final next = await ref
          .read(homeRepositoryProvider)
          .outOfStockAlerts(page: page.nextPage);
      if (!_current(epoch)) return;
      _page = _page!.append(next, idOf: _keyOf);
    } catch (error) {
      if (!_current(epoch)) return;
      _page = _page!.failedNext(error);
    }
    state = _compose();
  }

  Future<void> _loadFirst(int epoch, CancelToken cancel) async {
    try {
      final first = await ref
          .read(homeRepositoryProvider)
          .outOfStockAlerts(page: 1, cancelToken: cancel);
      if (!_current(epoch)) return;
      _page = const PagedItems<StockAlert>().append(first, idOf: _keyOf);
      _error = null;
    } catch (error) {
      if (!_current(epoch)) return;
      _error = error;
    }
    _loading = false;
    state = _compose();
  }

  bool _current(int epoch) => ref.mounted && epoch == _epoch;

  OutOfStockState _compose() => OutOfStockState(
    allowed: true,
    page: _page,
    loading: _loading,
    error: _error,
  );

  static Object? _keyOf(StockAlert alert) => alert.key;
}

/// The refresh hook for M3 and M4 screens that change stock. Does nothing
/// when Home isn't showing the button.
extension OutOfStockRefX on Ref {
  void invalidateOutOfStock() {
    if (exists(outOfStockProvider)) invalidate(outOfStockProvider);
  }
}

extension OutOfStockWidgetRefX on WidgetRef {
  void invalidateOutOfStock() {
    if (exists(outOfStockProvider)) invalidate(outOfStockProvider);
  }
}
