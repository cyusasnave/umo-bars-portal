import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';

/// What a paged list holds between pages. Notifiers keep one of these and
/// [append] each page as it arrives; it drops rows already shown (a row can
/// move between pages while the list is open).
class PagedItems<T> {
  const PagedItems({
    this.items = const [],
    this.nextPage = 1,
    this.hasMore = true,
    this.total,
    this.loadingMore = false,
    this.loadMoreError,
  });

  final List<T> items;

  /// 1-based, as the API counts pages.
  final int nextPage;
  final bool hasMore;

  /// `pagination.totalElements` of the last page read.
  final int? total;
  final bool loadingMore;
  final Object? loadMoreError;

  bool get isEmpty => items.isEmpty && !hasMore;

  PagedItems<T> append(Paged<T> page, {Object? Function(T item)? idOf}) {
    final seen = idOf == null ? null : {for (final i in items) idOf(i)};
    final fresh = seen == null
        ? page.items
        : page.items.where((i) => seen.add(idOf!(i))).toList(growable: false);
    return PagedItems(
      items: [...items, ...fresh],
      nextPage: page.pagination.pageNumber + 1,
      hasMore: page.hasMore && page.items.isNotEmpty,
      total: page.totalElements,
    );
  }

  PagedItems<T> loadingNext() => _copy(loadingMore: true, loadMoreError: null);

  PagedItems<T> failedNext(Object error) =>
      _copy(loadingMore: false, loadMoreError: error);

  PagedItems<T> _copy({required bool loadingMore, Object? loadMoreError}) =>
      PagedItems(
        items: items,
        nextPage: nextPage,
        hasMore: hasMore,
        total: total,
        loadingMore: loadingMore,
        loadMoreError: loadMoreError,
      );
}

/// A lazily built list that asks for the next page when its last
/// [loadAheadRows] rows come into view, shows "Loading more" with the ring
/// spinner meanwhile, and "Couldn't load more · Retry" when a later page
/// fails. The first page's loading, error and empty states belong to the
/// caller (skeleton rows, [ErrorStateView], an empty card).
///
/// In a sheet, pass the sheet builder's [controller] and [shrinkWrap] so the
/// sheet hugs a short list and a drag at its top moves the sheet.
class PagedList<T> extends StatefulWidget {
  const PagedList({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.hasMore,
    required this.onLoadMore,
    this.loadingMore = false,
    this.loadMoreError,
    this.onRetry,
    this.controller,
    this.padding = EdgeInsets.zero,
    this.shrinkWrap = false,
    this.separated = true,
    this.loadAheadRows = 5,
    this.header,
    this.physics,
  });

  final List<T> items;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final bool hasMore;
  final bool loadingMore;
  final Object? loadMoreError;
  final VoidCallback onLoadMore;

  /// Retries the failed page; defaults to [onLoadMore].
  final VoidCallback? onRetry;
  final ScrollController? controller;
  final EdgeInsets padding;
  final bool shrinkWrap;

  /// Full-width 1 pt #E4E4E7 lines between rows.
  final bool separated;
  final int loadAheadRows;

  /// Scrolls with the rows, above them (e.g. a sheet's "6 products …" line).
  final Widget? header;
  final ScrollPhysics? physics;

  @override
  State<PagedList<T>> createState() => _PagedListState<T>();
}

class _PagedListState<T> extends State<PagedList<T>> {
  int? _requestedAt;
  DateTime? _fadeUntil;

  bool get _canLoad =>
      widget.hasMore && !widget.loadingMore && widget.loadMoreError == null;

  void _maybeLoad(int index) {
    final count = widget.items.length;
    if (!_canLoad || index < count - widget.loadAheadRows) return;
    if (_requestedAt == count) return;
    _requestedAt = count;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _canLoad) widget.onLoadMore();
    });
  }

  @override
  void didUpdateWidget(PagedList<T> old) {
    super.didUpdateWidget(old);
    // A retry or a reset list may ask again for the same length.
    if (widget.loadMoreError == null && old.loadMoreError != null) {
      _requestedAt = null;
    }
    if (widget.items.length < old.items.length) _requestedAt = null;
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    if (items.isNotEmpty) {
      _fadeUntil ??= DateTime.now().add(const Duration(milliseconds: 600));
    }
    final hasHeader = widget.header != null;
    final hasFooter = widget.loadingMore || widget.loadMoreError != null;
    final offset = hasHeader ? 1 : 0;
    final count = offset + items.length + (hasFooter ? 1 : 0);

    return ListView.builder(
      controller: widget.controller,
      padding: widget.padding,
      shrinkWrap: widget.shrinkWrap,
      physics: widget.physics,
      itemCount: count,
      itemBuilder: (context, i) {
        if (hasHeader && i == 0) return widget.header!;
        final index = i - offset;
        if (index >= items.length) return _footer(context);
        _maybeLoad(index);
        Widget row = widget.itemBuilder(context, items[index], index);
        if (widget.separated && index > 0) {
          row = DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: UmoColors.hairline)),
            ),
            child: row,
          );
        }
        final fadeUntil = _fadeUntil;
        if (fadeUntil != null && DateTime.now().isBefore(fadeUntil)) {
          row = FadeInRise(index: index, child: row);
        }
        return row;
      },
    );
  }

  Widget _footer(BuildContext context) {
    final l10n = context.l10n;
    if (widget.loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: InlineRetry(
          message: l10n.listLoadMoreFailed,
          retryLabel: l10n.retry,
          onRetry: widget.onRetry ?? widget.onLoadMore,
          center: true,
        ),
      );
    }
    return const LoadingMoreRow();
  }
}

/// "Loading more" with the 16 pt ring spinner, centred, 13/18 #52525B.
class LoadingMoreRow extends StatelessWidget {
  const LoadingMoreRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            const UmoSpinner(),
            Flexible(
              child: Text(
                context.l10n.listLoadingMore,
                style: UmoType.footnote,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
