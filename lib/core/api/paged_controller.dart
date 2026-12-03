import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';

/// What a paged list shows, from a [PagedController].
///
/// - [showSkeleton]: nothing to show yet (first load, a business switch,
///   waiting for T or the gate).
/// - [showError]: nothing on screen and page 1 failed, or the list can't get
///   ready ([PagedController.blockedBy], e.g. T failed); [offline] picks the
///   no-connection card. Try again → [PagedController.refresh].
/// - Otherwise [page]'s rows, at 70% while [dimmed]; the empty card when
///   [isEmpty]; an inline notice when [refreshError] is set (rows stay).
@immutable
class PagedState<T, Q> {
  const PagedState({
    required this.query,
    this.page,
    this.dimmed = false,
    this.loading = false,
    this.error,
    this.allowed = true,
  });

  /// The query asked for (period, search, filters…).
  final Q query;

  /// The rows on screen; null until page 1 has arrived for this business.
  final PagedItems<T>? page;

  /// [page] belongs to an earlier query: dim it until page 1 of [query]
  /// lands. A pull to refresh keeps the rows at full strength.
  final bool dimmed;

  /// Page 1 is loading (first load, a query change, a refresh).
  final bool loading;

  /// Why page 1 of [query] failed; cleared when page 1 starts again.
  final Object? error;

  /// False only when the gate answered no: nothing is fetched or shown.
  final bool allowed;

  List<T> get items => page?.items ?? const [];

  /// `pagination.totalElements` of the last page read.
  int? get total => page?.total;

  /// Page 1's raw metadata (the list's totals); empty until it arrives. It
  /// belongs to [page], so it dims with the rows while [dimmed].
  Map<String, Object?> get metadata => page?.metadata ?? const {};
  bool get hasMore => page?.hasMore ?? false;
  bool get loadingMore => page?.loadingMore ?? false;
  Object? get loadMoreError => page?.loadMoreError;

  bool get showSkeleton => allowed && page == null && error == null;
  bool get showError => allowed && page == null && error != null;
  bool get offline => isOfflineError(error);

  /// Page 1 came back with no rows (check [dimmed] for an older query's).
  bool get isEmpty => page?.isEmpty ?? false;

  /// A failed refresh or query change with rows on screen.
  Object? get refreshError => page == null ? null : error;
}

/// One paged list (20 a page or whatever [fetch] asks for) for the active
/// business, holding its own query so that a search, filter or period
/// change keeps the old rows dimmed until page 1 of the new query lands,
/// instead of a skeleton.
///
/// - Keyed by `activeBusinessIdProvider`: a switch shows the skeleton and
///   reloads; A → none → A (a refused switch) keeps A's rows.
/// - With a [gate], nothing is fetched until it answers yes.
/// - A newer page 1 always wins: earlier requests are cancelled and their
///   answers dropped.
/// - Rows already shown are dropped from later pages ([idOf]).
/// - Q must have value equality (a record or a class with `==`).
///
/// ```dart
/// final openOrdersProvider = NotifierProvider<OpenOrders,
///     PagedState<SaleDraft, OrdersQuery>>(OpenOrders.new);
///
/// class OpenOrders extends PagedController<SaleDraft, OrdersQuery> {
///   @override
///   OrdersQuery get initialQuery => const OrdersQuery();
///   @override
///   OrdersQuery watchQuery(OrdersQuery query) =>
///       query.copyWith(period: ref.watch(ordersPeriodProvider));
///   @override
///   bool isReady(OrdersQuery query) => query.period != null;
///   @override
///   Object? blockedBy(OrdersQuery query) => query.period == null
///       ? ref.watch(businessDayProvider.select(settledBusinessDayError))
///       : null;
///   @override
///   Future<void> prepare() =>
///       ref.read(businessDayProvider.notifier).refresh();
///   @override
///   Future<Paged<SaleDraft>> fetch(q, page, cancel) => …;
///   @override
///   Object? idOf(SaleDraft row) => row.id;
/// }
/// ```
abstract class PagedController<T, Q> extends Notifier<PagedState<T, Q>> {
  /// The query a new controller starts with.
  Q get initialQuery;

  /// Page [page] (1-based) of [query].
  Future<Paged<T>> fetch(Q query, int page, CancelToken cancelToken);

  /// Rows with the same id show once; null ids are never merged.
  Object? idOf(T item) => null;

  /// Fetch only when this route scope is granted.
  Gate? get gate => null;

  /// Runs in every build with the query held so far: watch providers here
  /// (the screen's period, T) and return the query to show. A change of
  /// what it watches reloads page 1 with the rows dimmed.
  Q watchQuery(Q query) => query;

  /// False holds the list on its skeleton without fetching (e.g. while the
  /// period waits for T).
  bool isReady(Q query) => true;

  /// While not [isReady]: why the list can't get ready (T failed), shown as
  /// page 1's error instead of an endless skeleton; null while it is only
  /// waiting. Runs in build, so it may watch providers.
  Object? blockedBy(Q query) => null;

  /// What [refresh] runs first while not [isReady] (e.g. refetch T). Should
  /// not throw.
  Future<void> prepare() async {}

  /// What the rows belong to; nothing is fetched while it is null and a
  /// change shows the skeleton and reloads. Staff lists override it with
  /// `ref.watch(staffScopeProvider)`.
  String? watchScope() => ref.watch(activeBusinessIdProvider);

  late Q _query;
  bool _hasQuery = false;
  String? _businessId;
  _Rows<T, Q>? _rows;
  _Failure<Q>? _failure;
  _Load<Q>? _first;
  bool _moreDropped = false;
  bool _force = false;
  int _epoch = 0;

  /// The query asked for.
  Q get query => _query;

  @override
  PagedState<T, Q> build() {
    final businessId = watchScope();
    final gate = this.gate;
    final allowed = gate == null ? true : ref.watch(allowsProvider(gate));
    final query = watchQuery(_hasQuery ? _query : initialQuery);
    _query = query;
    _hasQuery = true;
    // The previous build's requests were cancelled when this one was
    // scheduled; the epoch drops their late answers.
    final epoch = ++_epoch;
    _first = null;
    if (businessId != null && businessId != _businessId) {
      _businessId = businessId;
      _rows = null;
      _failure = null;
    }
    final rows = _rows;
    final cutOff = rows != null && rows.items.loadingMore;
    if (cutOff) _rows = _Rows(rows.query, _settled(rows.items));

    if (businessId == null || allowed != true || !isReady(query)) {
      _force = false;
      return _compose(
        allowed: allowed != false,
        hidden: businessId == null || allowed == false,
        blocked: businessId != null && allowed == true
            ? blockedBy(query)
            : null,
      );
    }
    final loaded = rows != null && rows.query == query;
    final failed = _failure != null && _failure!.query == query;
    if (_force || (!loaded && !failed)) {
      _startFirst(epoch, query);
    } else if (cutOff || _moreDropped) {
      // A next page cut off (or dropped) by an unrelated rebuild asks again.
      _moreDropped = false;
      scheduleMicrotask(() {
        if (_current(epoch)) loadMore();
      });
    }
    _force = false;
    return _compose();
  }

  /// A new search, filter or period: page 1 of [query] loads with the
  /// current rows dimmed. The same query does nothing (use [refresh]).
  void setQuery(Q query) {
    if (_hasQuery && query == _query) return;
    _query = query;
    _hasQuery = true;
    ref.invalidateSelf();
  }

  void updateQuery(Q Function(Q query) change) => setQuery(change(_query));

  /// Page 1 again (pull to refresh, Try again, the inline notice), keeping
  /// the rows at full strength. Joins a page 1 already loading for this
  /// query. While not ready it runs [prepare] first (T again after it
  /// failed). Completes when it has loaded or failed; never throws.
  Future<void> refresh() async {
    if (_hasQuery && !isReady(_query)) {
      try {
        await prepare();
      } catch (_) {
        // blockedBy reports why the list still can't load.
      }
      if (!ref.mounted) return;
      // Runs the build T's arrival scheduled, which starts page 1.
      state;
    }
    final running = _first;
    if (running != null && running.query == _query) return running.future;
    _force = true;
    ref.invalidateSelf();
    // Reading the state runs build now, which starts page 1.
    state;
    return _first?.future ?? Future<void>.value();
  }

  /// The next page, when the list nears its end. Does nothing while page 1
  /// loads, after a failed page (see [retryMore]) or at the end.
  Future<void> loadMore() async {
    final rows = _rows;
    if (rows == null || rows.query != _query) return;
    if (_first != null) {
      // Asked again if page 1 fails and these rows stay.
      _moreDropped = true;
      return;
    }
    final items = rows.items;
    if (!items.hasMore || items.loadingMore || items.loadMoreError != null) {
      return;
    }
    final epoch = _epoch;
    final cancel = CancelToken();
    ref.onDispose(cancel.cancel);
    _rows = _Rows(rows.query, items.loadingNext());
    state = _compose();
    try {
      final next = await fetch(rows.query, items.nextPage, cancel);
      if (!_current(epoch)) return;
      _rows = _Rows(rows.query, _rows!.items.append(next, idOf: _keyOf));
    } catch (error) {
      if (!_current(epoch)) return;
      _rows = _Rows(rows.query, _rows!.items.failedNext(error));
    }
    state = _compose();
  }

  /// Retry on "Couldn't load more".
  Future<void> retryMore() {
    final rows = _rows;
    if (rows == null || rows.items.loadMoreError == null) {
      return Future<void>.value();
    }
    _rows = _Rows(rows.query, _settled(rows.items));
    return loadMore();
  }

  void _startFirst(int epoch, Q query) {
    final cancel = CancelToken();
    ref.onDispose(cancel.cancel);
    _failure = null;
    _first = _Load(query, _loadFirst(epoch, query, cancel));
  }

  Future<void> _loadFirst(int epoch, Q query, CancelToken cancel) async {
    try {
      final first = await fetch(query, 1, cancel);
      if (!_current(epoch)) return;
      _rows = _Rows(query, PagedItems<T>().append(first, idOf: _keyOf));
      _moreDropped = false;
    } catch (error) {
      if (!_current(epoch)) return;
      _failure = _Failure(query, error);
    }
    _first = null;
    state = _compose();
    if (_moreDropped) {
      _moreDropped = false;
      loadMore();
    }
  }

  bool _current(int epoch) => ref.mounted && epoch == _epoch;

  // A fresh object never matches, so rows without an id are all kept.
  Object _keyOf(T item) => idOf(item) ?? Object();

  PagedState<T, Q> _compose({
    bool allowed = true,
    bool hidden = false,
    Object? blocked,
  }) {
    final rows = hidden ? null : _rows;
    final failure = _failure;
    return PagedState(
      query: _query,
      page: rows?.items,
      dimmed: rows != null && rows.query != _query,
      loading: _first != null,
      error:
          (failure != null && failure.query == _query ? failure.error : null) ??
          blocked,
      allowed: allowed,
    );
  }

  static PagedItems<R> _settled<R>(PagedItems<R> items) => PagedItems(
    items: items.items,
    nextPage: items.nextPage,
    hasMore: items.hasMore,
    total: items.total,
    metadata: items.metadata,
  );
}

class _Rows<T, Q> {
  const _Rows(this.query, this.items);

  final Q query;
  final PagedItems<T> items;
}

class _Failure<Q> {
  const _Failure(this.query, this.error);

  final Q query;
  final Object error;
}

class _Load<Q> {
  const _Load(this.query, this.future);

  final Q query;
  final Future<void> future;
}
