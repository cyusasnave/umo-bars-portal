import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';

/// A tall searchable picker (Canvas 0 SheetPicker, Canvas 5 look): the white
/// sheet at full height with [title] and Close, the in-sheet search (focused
/// on open, so the keyboard rises with it), then rows paged from [fetch]
/// (page 1 again 300 ms after typing stops; older answers are cancelled).
/// Tapping a row picks it and closes the sheet; dismissing returns null.
///
/// Rows: 56 pt, title 17/22 500 (wraps), optional subtitle 15/20 #52525B,
/// a blue check on the [isSelected] row, hairlines between rows, inset 16.
///
/// States: skeleton rows on the first load, rows dimmed while a new search
/// loads, the offline or error card when page 1 fails, a notice above the
/// rows when a later search fails, "No results for “…”" ([noResults]) or
/// [emptyTitle] when nothing comes back, and the list's "Loading more" /
/// "Couldn’t load more. · Retry" footer.
Future<T?> showPickerSheet<T>(
  BuildContext context, {
  required String title,
  required String searchPlaceholder,
  required Future<Paged<T>> Function(
    String query,
    int page,
    CancelToken cancelToken,
  )
  fetch,
  required String Function(T item) titleOf,
  String? Function(T item)? subtitleOf,
  bool Function(T item)? isSelected,
  Object? Function(T item)? idOf,
  String Function(String query)? noResults,
  String? emptyTitle,
  String? loadingLabel,
}) {
  return showUmoSheet<T>(
    context,
    title: title,
    builder: (context, controller) => _PickerBody<T>(
      controller: controller,
      searchPlaceholder: searchPlaceholder,
      fetch: fetch,
      titleOf: titleOf,
      subtitleOf: subtitleOf,
      isSelected: isSelected,
      idOf: idOf,
      noResults: noResults,
      emptyTitle: emptyTitle,
      loadingLabel: loadingLabel,
    ),
  );
}

class _PickerBody<T> extends StatefulWidget {
  const _PickerBody({
    required this.controller,
    required this.searchPlaceholder,
    required this.fetch,
    required this.titleOf,
    required this.subtitleOf,
    required this.isSelected,
    required this.idOf,
    required this.noResults,
    required this.emptyTitle,
    required this.loadingLabel,
  });

  final ScrollController controller;
  final String searchPlaceholder;
  final Future<Paged<T>> Function(String, int, CancelToken) fetch;
  final String Function(T item) titleOf;
  final String? Function(T item)? subtitleOf;
  final bool Function(T item)? isSelected;
  final Object? Function(T item)? idOf;
  final String Function(String query)? noResults;
  final String? emptyTitle;
  final String? loadingLabel;

  @override
  State<_PickerBody<T>> createState() => _PickerBodyState<T>();
}

class _PickerBodyState<T> extends State<_PickerBody<T>> {
  String _query = '';

  /// The query [_page] answers (rows stay up while a newer one loads).
  String _shownQuery = '';
  PagedItems<T>? _page;
  bool _loading = false;
  Object? _error;
  int _epoch = 0;
  CancelToken? _cancel;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _cancel?.cancel();
    super.dispose();
  }

  bool _current(int epoch) => mounted && epoch == _epoch;

  Future<void> _load() async {
    final epoch = ++_epoch;
    _cancel?.cancel();
    final cancel = _cancel = CancelToken();
    final query = _query;
    setState(() => _loading = true);
    try {
      final first = await widget.fetch(query, 1, cancel);
      if (!_current(epoch)) return;
      setState(() {
        _page = PagedItems<T>().append(first, idOf: widget.idOf);
        _shownQuery = query;
        _error = null;
        _loading = false;
      });
    } catch (error) {
      if (!_current(epoch)) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    final page = _page;
    if (page == null || _loading || !page.hasMore || page.loadingMore) return;
    final epoch = _epoch;
    setState(() => _page = page.loadingNext());
    try {
      final next = await widget.fetch(_shownQuery, page.nextPage, _cancel!);
      if (!_current(epoch)) return;
      setState(() => _page = _page!.append(next, idOf: widget.idOf));
    } catch (error) {
      if (!_current(epoch)) return;
      setState(() => _page = _page!.failedNext(error));
    }
  }

  void _search(String query) {
    _query = query;
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 2),
          child: UmoSearchField(
            placeholder: widget.searchPlaceholder,
            tone: UmoSearchFieldTone.sheet,
            autofocus: true,
            onQuery: _search,
          ),
        ),
        Expanded(child: _body(context)),
      ],
    );
  }

  Widget _body(BuildContext context) {
    final l10n = context.l10n;
    final bottom = umoSheetBottomMargin(context);
    final page = _page;

    if (page == null) {
      final Widget child = _error != null && !_loading
          ? Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, bottom),
              child: ErrorStateView(error: _error!, onRetry: _load),
            )
          : _Loading(label: widget.loadingLabel ?? l10n.listLoadingA11y);
      return SingleChildScrollView(controller: widget.controller, child: child);
    }

    final notice = _error != null && !_loading
        ? Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: InlineNotice(
              lead: isOfflineError(_error)
                  ? l10n.noConnectionTitle
                  : l10n.errorTitle,
              actionLabel: l10n.tryAgain,
              onAction: _load,
            ),
          )
        : null;

    if (page.isEmpty) {
      final query = _shownQuery;
      return SingleChildScrollView(
        controller: widget.controller,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?notice,
            DimWhileLoading(
              loading: _loading,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 32, 16, bottom),
                child: StateCard(
                  variant: StateCardVariant.list,
                  bare: true,
                  liveRegion: true,
                  icon: Symbols.search_off_rounded,
                  title: query.isEmpty
                      ? (widget.emptyTitle ?? l10n.listPickerEmpty)
                      : (widget.noResults?.call(query) ??
                            l10n.listNoResults(query)),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return DimWhileLoading(
      loading: _loading,
      child: PagedList<T>(
        key: ValueKey(_shownQuery),
        items: page.items,
        hasMore: page.hasMore,
        loadingMore: page.loadingMore,
        loadMoreError: page.loadMoreError,
        onLoadMore: _loadMore,
        controller: widget.controller,
        separated: false,
        padding: EdgeInsets.only(top: 4, bottom: bottom),
        header: notice,
        itemBuilder: (context, item, index) => _PickerRow(
          title: widget.titleOf(item),
          subtitle: widget.subtitleOf?.call(item),
          selected: widget.isSelected?.call(item),
          divider: index > 0,
          onTap: () => Navigator.pop(context, item),
        ),
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.divider,
    required this.onTap,
  });

  final String title;
  final String? subtitle;

  /// Null when the picker has no current value.
  final bool? selected;
  final bool divider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final row = Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      haptic: UmoHaptic.selection,
      button: selected == null,
      checked: selected,
      inMutuallyExclusiveGroup: selected == null ? null : true,
      semanticLabel: [title, ?subtitle].join(', '),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 10, 10),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(title, style: UmoType.bodyStrong),
                    if (subtitle != null)
                      Text(subtitle!, style: UmoType.metaTabular),
                  ],
                ),
              ),
              if (selected == true)
                const Icon(
                  Symbols.check_rounded,
                  size: 22,
                  color: UmoColors.primary,
                ),
            ],
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: divider
          ? DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: UmoColors.hairline)),
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 1),
                child: row,
              ),
            )
          : row,
    );
  }
}

/// Six skeleton rows in the picker row's shape under one status node.
class _Loading extends StatelessWidget {
  const _Loading({required this.label});

  final String label;

  static const _widths = [0.62, 0.48, 0.70, 0.55, 0.42, 0.66];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < _widths.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: UmoColors.hairline,
                  ),
                SizedBox(
                  height: 56,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: _widths[i],
                        child: const Skeleton(height: 14),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
