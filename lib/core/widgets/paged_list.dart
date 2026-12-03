import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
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
    this.metadata = const {},
  });

  final List<T> items;

  /// 1-based, as the API counts pages.
  final int nextPage;
  final bool hasMore;

  /// `pagination.totalElements` of the last page read.
  final int? total;
  final bool loadingMore;
  final Object? loadMoreError;

  /// Page 1's [Paged.rawMetadata] (the list's totals, strings kept): later
  /// pages and the load-more states keep it.
  final Map<String, Object?> metadata;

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
      metadata: nextPage <= 1 ? page.rawMetadata : metadata,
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
        metadata: metadata,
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
  // The rows that last asked for more. Loading and failing keep the same
  // list while a new page or a reload builds a new one, so a page 1 with as
  // many rows as before, or a page that added nothing, can still ask.
  List<T>? _requestedFor;
  DateTime? _fadeUntil;

  bool get _canLoad =>
      widget.hasMore && !widget.loadingMore && widget.loadMoreError == null;

  void _maybeLoad(int index) {
    final items = widget.items;
    if (!_canLoad || index < items.length - widget.loadAheadRows) return;
    if (identical(_requestedFor, items)) return;
    _requestedFor = items;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _canLoad) widget.onLoadMore();
    });
  }

  @override
  void didUpdateWidget(PagedList<T> old) {
    super.didUpdateWidget(old);
    // A retry may ask again for the same rows.
    if (widget.loadMoreError == null && old.loadMoreError != null) {
      _requestedFor = null;
    }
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
/// Under a list card the board puts it 16 pt below the card with no
/// padding of its own ([padding] zero).
class LoadingMoreRow extends StatelessWidget {
  const LoadingMoreRow({
    super.key,
    this.padding = const EdgeInsets.symmetric(vertical: 14),
  });

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: padding,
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

/// The rows of a paged list inside one white card (radius 20, the card
/// shadow), for a [CustomScrollView]: hairlines between rows, the first and
/// last rows clipped to the corners so pressed fills stay inside, rows
/// fading in (FadeInRise, 30 ms stagger) only during the first 600 ms after
/// the list first shows, and the next page asked for when the last
/// [loadAheadRows] rows are built. "Loading more" or "Couldn’t load more. ·
/// Retry" sits [footerGap] under the card, outside it.
///
/// [dimmed] keeps the rows at 70% while a new query's page 1 loads (150 ms),
/// and asks for no next page meanwhile.
/// An empty [page] draws nothing: page 1's skeleton, error and empty states
/// belong to the caller. A plain list (no paging) passes
/// `PagedItems(items: rows, hasMore: false)`. Key it to replay the fade
/// (e.g. by business).
class PagedCardSliver<T> extends StatefulWidget {
  const PagedCardSliver({
    super.key,
    required this.page,
    required this.itemBuilder,
    this.onLoadMore,
    this.onRetry,
    this.loadAheadRows = 5,
    this.dimmed = false,
    this.footerGap = 16,
  });

  final PagedItems<T> page;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final VoidCallback? onLoadMore;

  /// Retries the failed page; defaults to [onLoadMore].
  final VoidCallback? onRetry;
  final int loadAheadRows;
  final bool dimmed;
  final double footerGap;

  @override
  State<PagedCardSliver<T>> createState() => _PagedCardSliverState<T>();
}

class _PagedCardSliverState<T> extends State<PagedCardSliver<T>> {
  static const _radius = Radius.circular(UmoRadius.card);

  // As in PagedList: keyed to the rows list, not its length, so a reload
  // or a page that added nothing can ask again.
  List<T>? _requestedFor;
  DateTime? _fadeUntil;

  PagedItems<T> get _page => widget.page;

  bool get _canLoad =>
      widget.onLoadMore != null &&
      !widget.dimmed &&
      _page.hasMore &&
      !_page.loadingMore &&
      _page.loadMoreError == null;

  void _maybeLoad(int index) {
    final items = _page.items;
    if (!_canLoad || index < items.length - widget.loadAheadRows) return;
    if (identical(_requestedFor, items)) return;
    _requestedFor = items;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _canLoad) widget.onLoadMore!();
    });
  }

  @override
  void didUpdateWidget(PagedCardSliver<T> old) {
    super.didUpdateWidget(old);
    if (_page.loadMoreError == null && old.page.loadMoreError != null) {
      _requestedFor = null;
    }
  }

  Widget _row(BuildContext context, int index) {
    final items = _page.items;
    _maybeLoad(index);
    Widget row = widget.itemBuilder(context, items[index], index);
    if (index > 0) {
      // The 1 pt line adds to the row, as the board's border-top does.
      row = DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: UmoColors.hairline)),
        ),
        child: Padding(padding: const EdgeInsets.only(top: 1), child: row),
      );
    }
    final first = index == 0;
    final last = index == items.length - 1;
    if (first || last) {
      row = ClipRRect(
        borderRadius: BorderRadius.vertical(
          top: first ? _radius : Radius.zero,
          bottom: last ? _radius : Radius.zero,
        ),
        child: row,
      );
    }
    final fadeUntil = _fadeUntil;
    if (fadeUntil != null && DateTime.now().isBefore(fadeUntil)) {
      row = FadeInRise(index: index, child: row);
    }
    return row;
  }

  @override
  Widget build(BuildContext context) {
    final items = _page.items;
    if (items.isEmpty) return const SliverToBoxAdapter(child: SizedBox());
    _fadeUntil ??= DateTime.now().add(const Duration(milliseconds: 600));
    final reduced = UmoMotion.reduced(context);
    final l10n = context.l10n;

    Widget? footer;
    if (_page.loadMoreError != null) {
      footer = InlineRetry(
        message: l10n.listLoadMoreFailed,
        retryLabel: l10n.retry,
        onRetry: widget.onRetry ?? widget.onLoadMore ?? () {},
        center: true,
      );
    } else if (_page.loadingMore) {
      footer = const LoadingMoreRow(padding: EdgeInsets.zero);
    }

    return SliverAnimatedOpacity(
      opacity: widget.dimmed ? 0.7 : 1,
      duration: reduced ? Duration.zero : UmoMotion.select,
      curve: UmoMotion.ease,
      sliver: SliverMainAxisGroup(
        slivers: [
          DecoratedSliver(
            decoration: const BoxDecoration(
              color: UmoColors.surface,
              borderRadius: BorderRadius.all(_radius),
              boxShadow: UmoShadow.card,
            ),
            sliver: SliverList.builder(
              itemCount: items.length,
              itemBuilder: _row,
            ),
          ),
          if (footer != null)
            SliverPadding(
              padding: EdgeInsets.only(top: widget.footerGap),
              sliver: SliverToBoxAdapter(child: footer),
            ),
        ],
      ),
    );
  }
}

/// [PagedCardSliver] as a list to spread into a scroll view's slivers.
List<Widget> pagedCardSlivers<T>({
  Key? key,
  required PagedItems<T> page,
  required Widget Function(BuildContext context, T item, int index) itemBuilder,
  VoidCallback? onLoadMore,
  VoidCallback? onRetry,
  int loadAheadRows = 5,
  bool dimmed = false,
}) => [
  PagedCardSliver<T>(
    key: key,
    page: page,
    itemBuilder: itemBuilder,
    onLoadMore: onLoadMore,
    onRetry: onRetry,
    loadAheadRows: loadAheadRows,
    dimmed: dimmed,
  ),
];

/// The count under a Canvas 6 list ("5 movements", "1 ledger"), from
/// `pagination.totalElements`: centred 13/18 #71717A tabular figures,
/// padding 2 0 8 0, under the card's footer gap. Not a live region.
class ListEndCount extends StatelessWidget {
  const ListEndCount(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 8),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: UmoType.footnote.copyWith(color: UmoColors.textTertiary),
        ),
      ),
    );
  }
}
