import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/count.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/list_query.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';

/// What to count: one size=1 call on [path] per key, with that key's
/// [params] (Products' five quick chips: All, Low stock, Out of stock, Not
/// for sale, No opening stock).
@immutable
class LiveCountsQuery<K> {
  const LiveCountsQuery({required this.path, required this.params})
    : _specs = null;

  /// Counts on several paths, each with query-string [ListParams] or a
  /// JSON-header [ListQuery] (staff Home).
  const LiveCountsQuery.specs(Map<K, CountSpec> specs)
    : _specs = specs,
      path = '',
      params = const {};

  final String path;
  final Map<K, ListParams> params;
  final Map<K, CountSpec>? _specs;

  /// Every count to make, by key.
  Map<K, CountSpec> get specs =>
      _specs ??
      {
        for (final entry in params.entries)
          entry.key: CountSpec.params(path, entry.value),
      };
}

/// One size=1 count: [path] with [params] (query string) or [query] (the
/// JSON `query` header).
@immutable
class CountSpec {
  const CountSpec.params(this.path, ListParams this.params) : query = null;

  const CountSpec.query(this.path, ListQuery this.query) : params = null;

  final String path;
  final ListParams? params;
  final ListQuery? query;
}

/// The counts read for one scope ([LiveCountsNotifier.watchScope]: the
/// active business unless overridden). A key is missing while its first count
/// loads and when its call failed: hide that count, never show it as 0.
@immutable
class LiveCounts<K> {
  const LiveCounts({
    required this.businessId,
    required this.counts,
    this.loading = false,
  });

  final String businessId;
  final Map<K, int> counts;

  /// True while newer counts load; [counts] are then the last ones read.
  final bool loading;

  int? operator [](K key) => counts[key];
}

/// Counted quick chips that follow a list's search and filters. Extend it
/// and build the [query] from watched providers; every change re-reads all
/// the counts in parallel (connection errors retried), cancelling the calls
/// still running, and the last counts stay while the new ones load. Nothing
/// is counted without an active business or while [query] is null, and
/// counts of another business never show.
///
/// ```dart
/// final productCountsProvider = NotifierProvider.autoDispose<
///     ProductCounts, LiveCounts<ProductChip>?>(ProductCounts.new);
///
/// class ProductCounts extends LiveCountsNotifier<ProductChip> {
///   @override
///   LiveCountsQuery<ProductChip>? query() {
///     final search = ref.watch(productSearchProvider);
///     return LiveCountsQuery(path: '/core/product', params: {...});
///   }
/// }
///
/// ref.watch(productCountsProvider)?[ProductChip.low]; // null: hide it
/// ref.read(productCountsProvider.notifier).refresh(); // pull to refresh
/// ```
abstract class LiveCountsNotifier<K> extends Notifier<LiveCounts<K>?> {
  /// The calls to make; null to count nothing (no permission, say).
  LiveCountsQuery<K>? query();

  /// What the counts belong to; nothing is counted while it is null. Staff
  /// counts override it with `ref.watch(staffScopeProvider)`.
  String? watchScope() => ref.watch(activeBusinessIdProvider);

  @override
  LiveCounts<K>? build() {
    final businessId = watchScope();
    final query = businessId == null ? null : this.query();
    if (businessId == null || query == null || query.specs.isEmpty) {
      return null;
    }
    final cancel = CancelToken();
    var current = true;
    ref.onDispose(() {
      current = false;
      cancel.cancel();
    });
    _count(query, cancel).then((counts) {
      if (current) state = LiveCounts(businessId: businessId, counts: counts);
    });
    final last = stateOrNull;
    return last != null && last.businessId == businessId
        ? LiveCounts(businessId: businessId, counts: last.counts, loading: true)
        : null;
  }

  /// Reads every count again (pull to refresh, after a change elsewhere).
  void refresh() => ref.invalidateSelf();

  Future<Map<K, int>> _count(
    LiveCountsQuery<K> query,
    CancelToken cancel,
  ) async {
    final api = ref.read(apiClientProvider);
    final entries = await Future.wait([
      for (final entry in query.specs.entries)
        api
            .runRetrying(() => _request(entry.value, cancel))
            .then<MapEntry<K, int>?>((n) => MapEntry(entry.key, n))
            .catchError((Object _) => null),
    ]);
    return Map.unmodifiable({
      for (final entry in entries.whereType<MapEntry<K, int>>())
        entry.key: entry.value,
    });
  }

  static ApiRequest<int> _request(CountSpec spec, CancelToken cancel) {
    final query = spec.query;
    return query != null
        ? QueryCountRequest(spec.path, query, cancelToken: cancel)
        : CountRequest(spec.path, spec.params!, cancelToken: cancel);
  }
}
