import 'dart:async';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:umo_bars_portal/core/api/paged.dart';

/// A list that never says it ended stops here (200,000 rows at 200).
const _maxPages = 1000;

/// Page [page] (1-based) of the list being exported, [size] rows a page.
typedef ExportPageFetch<T> = Future<Paged<T>> Function(
  int page,
  int size,
  CancelToken cancelToken,
);

/// Every row of a list for an export: page 1, then the remaining pages (up to
/// [parallel] at a time), [size] rows each, in the list's order. Never one
/// huge page and never the screen's current page (the portal's bug). Rows
/// seen on an earlier page are dropped by [idOf] (a sale landing mid-export
/// shifts the pages by one).
///
/// Stops at the first failure and cancels the requests still running;
/// cancelling [cancelToken] cancels them all.
///
/// ```dart
/// final drafts = await fetchAllPages(
///   (page, size, cancel) => repo.drafts(
///     query.params(page: page, size: size),
///     cancelToken: cancel,
///   ),
///   cancelToken: cancel,
///   idOf: (d) => d.id,
/// );
/// ```
Future<List<T>> fetchAllPages<T>(
  ExportPageFetch<T> fetch, {
  required CancelToken cancelToken,
  int size = 200,
  int parallel = 3,
  Object? Function(T item)? idOf,
}) async {
  assert(size > 0 && parallel > 0);
  final inner = CancelToken();
  unawaited(
    cancelToken.whenCancel.then((e) {
      if (!inner.isCancelled) inner.cancel(e.message);
    }),
  );
  try {
    final first = await fetch(1, size, inner);
    final pages = <List<T>>[first.items];
    var next = 2;
    var hasMore = first.hasMore && first.items.isNotEmpty;

    // The pages pagination announced, a few at a time.
    final known = math.min(first.pagination.totalPages, _maxPages);
    if (hasMore && known >= next) {
      final rest = List<List<T>?>.filled(known - 1, null);
      var lastHasMore = true;
      Future<void> worker() async {
        while (next <= known) {
          final page = next++;
          final result = await fetch(page, size, inner);
          rest[page - 2] = result.items;
          if (page == known) {
            lastHasMore = result.hasMore && result.items.isNotEmpty;
          }
        }
      }

      await Future.wait([
        for (var i = 0; i < math.min(parallel, known - 1); i++) worker(),
      ], eagerError: true);
      for (final items in rest) {
        pages.add(items ?? <T>[]);
      }
      hasMore = lastHasMore;
      next = known + 1;
    }

    // Rows that arrived after page 1, or pagination without totalPages.
    while (hasMore && next <= _maxPages) {
      final result = await fetch(next++, size, inner);
      pages.add(result.items);
      hasMore = result.hasMore && result.items.isNotEmpty;
    }

    final seen = <Object>{};
    final rows = <T>[];
    for (final items in pages) {
      for (final item in items) {
        final id = idOf?.call(item);
        if (id == null || seen.add(id)) rows.add(item);
      }
    }
    return rows;
  } catch (_) {
    if (!inner.isCancelled) inner.cancel();
    rethrow;
  }
}
