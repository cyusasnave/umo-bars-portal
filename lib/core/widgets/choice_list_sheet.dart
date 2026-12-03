import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/filter_sheet.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';

export 'package:umo_bars_portal/core/widgets/filter_sheet.dart'
    show FilterApplied, FilterSheetResult;

/// One page of choices for a searchable [showChoiceListSheet].
typedef ChoicePageFetcher<T> = Future<Paged<T>> Function(
  String query,
  int page,
  CancelToken cancelToken,
);

/// A single-choice filter row (Canvas 6 ".row" in a filter sheet): min 52,
/// padding-left 4, the 17/22 500 [title] wrapping, the 22 pt blue `check`
/// on the [selected] row, a 1 pt #E4E4E7 line above when [divider]. Pressed
/// #F4F4F5; a radio for screen readers; a selection haptic.
class ChoiceListRow extends StatelessWidget {
  const ChoiceListRow({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.divider = false,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: divider
            ? const Border(top: BorderSide(color: UmoColors.hairline))
            : null,
      ),
      child: Pressable(
        onTap: onTap,
        scale: 1,
        pressedColor: UmoColors.surfacePressed,
        haptic: UmoHaptic.selection,
        button: false,
        checked: selected,
        inMutuallyExclusiveGroup: true,
        semanticLabel: title,
        excludeSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 0, 8),
            child: Row(
              spacing: 12,
              children: [
                Expanded(child: Text(title, style: UmoType.bodyStrong)),
                Opacity(
                  opacity: selected ? 1 : 0,
                  child: const Icon(
                    Symbols.check_rounded,
                    size: 22,
                    color: UmoColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Radio rows for one filter value, "Any …" first ([anyLabel], selected
/// while nothing is), then each of [options]. Lay it in a filter sheet
/// section, or let [showChoiceListSheet] build the whole sheet.
class ChoiceListSection<T> extends StatelessWidget {
  const ChoiceListSection({
    super.key,
    required this.options,
    required this.titleOf,
    required this.isSelected,
    required this.onChanged,
    this.anyLabel,
    this.semanticLabel,
  });

  final List<T> options;
  final String Function(T option) titleOf;
  final bool Function(T option) isSelected;

  /// The picked option, or null for "Any …".
  final ValueChanged<T?> onChanged;
  final String? anyLabel;

  /// The radio group's name ("Filter by server").
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final any = anyLabel;
    final anySelected = !options.any(isSelected);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.radioGroup,
      label: semanticLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (any != null)
            ChoiceListRow(
              title: any,
              selected: anySelected,
              onTap: () => onChanged(null),
            ),
          for (var i = 0; i < options.length; i++)
            ChoiceListRow(
              title: titleOf(options[i]),
              selected: isSelected(options[i]),
              divider: any != null || i > 0,
              onTap: () => onChanged(options[i]),
            ),
        ],
      ),
    );
  }
}

/// A single-choice filter sheet (Canvas 6 "Filter by product", "Filter by
/// server"): [title] and Close (no "Clear all": [anyLabel] clears), the
/// radio rows, and the pinned button.
///
/// The rows come from [load] (one list read when the sheet opens: three
/// placeholder rows meanwhile, an inline notice with Try again on failure)
/// or from [search] (paged, with the sheet-tone search field pinned under
/// the header: page 1 again 300 ms after typing stops, six placeholder rows
/// on the first load, rows dimmed while a new search loads, "No results for
/// “…”", "Loading more" at the end). The draft is a [V] ([valueOf] of the
/// tapped row, null for "Any …"), so the applied choice stays picked even
/// when a search hides its row.
///
/// The button counts like [showFilterSheet]'s when [count] is given ("Show
/// 2 clients", off with [noMatchLabel] at 0), else reads [applyLabel]
/// ("Apply filter").
///
/// Resolves to [FilterApplied] with the draft, or null when closed.
Future<FilterSheetResult<V?>?> showChoiceListSheet<T, V>(
  BuildContext context, {
  required String title,
  required V? initial,
  required String anyLabel,
  required String Function(T option) titleOf,
  required V Function(T option) valueOf,
  Future<List<T>> Function(CancelToken cancelToken)? load,
  ChoicePageFetcher<T>? search,
  Object? Function(T option)? idOf,
  String? searchPlaceholder,
  String? loadingLabel,
  Future<int> Function(V? draft, CancelToken cancelToken)? count,
  String Function(int count)? showLabel,
  String? noMatchLabel,
  String? fallbackLabel,
  int? initialCount,
  String? applyLabel,
}) {
  assert(
    (load == null) != (search == null),
    'Pass exactly one of load or search.',
  );
  assert(search == null || searchPlaceholder != null);
  assert(
    count == null ||
        (showLabel != null && noMatchLabel != null && fallbackLabel != null),
    'A counted sheet needs showLabel, noMatchLabel and fallbackLabel.',
  );
  return showUmoSheet<FilterSheetResult<V?>>(
    context,
    semanticLabel: title,
    builder: (context, controller) => _ChoiceListSheet<T, V>(
      controller: controller,
      title: title,
      initial: initial,
      anyLabel: anyLabel,
      titleOf: titleOf,
      valueOf: valueOf,
      load: load,
      search: search,
      idOf: idOf,
      searchPlaceholder: searchPlaceholder,
      loadingLabel: loadingLabel,
      count: count,
      showLabel: showLabel,
      noMatchLabel: noMatchLabel,
      fallbackLabel: fallbackLabel,
      initialCount: initialCount,
      applyLabel: applyLabel,
    ),
  );
}

class _ChoiceListSheet<T, V> extends StatefulWidget {
  const _ChoiceListSheet({
    required this.controller,
    required this.title,
    required this.initial,
    required this.anyLabel,
    required this.titleOf,
    required this.valueOf,
    required this.load,
    required this.search,
    required this.idOf,
    required this.searchPlaceholder,
    required this.loadingLabel,
    required this.count,
    required this.showLabel,
    required this.noMatchLabel,
    required this.fallbackLabel,
    required this.initialCount,
    required this.applyLabel,
  });

  final ScrollController controller;
  final String title;
  final V? initial;
  final String anyLabel;
  final String Function(T option) titleOf;
  final V Function(T option) valueOf;
  final Future<List<T>> Function(CancelToken cancelToken)? load;
  final ChoicePageFetcher<T>? search;
  final Object? Function(T option)? idOf;
  final String? searchPlaceholder;
  final String? loadingLabel;
  final Future<int> Function(V? draft, CancelToken cancelToken)? count;
  final String Function(int count)? showLabel;
  final String? noMatchLabel;
  final String? fallbackLabel;
  final int? initialCount;
  final String? applyLabel;

  @override
  State<_ChoiceListSheet<T, V>> createState() => _ChoiceListSheetState<T, V>();
}

class _ChoiceListSheetState<T, V> extends State<_ChoiceListSheet<T, V>> {
  late V? _draft = widget.initial;
  String _query = '';

  /// The query [_page] answers; rows stay up while a newer one loads.
  String _shownQuery = '';
  PagedItems<T>? _page;
  bool _loading = false;
  Object? _error;
  int _epoch = 0;
  CancelToken? _cancel;

  bool get _paged => widget.search != null;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void dispose() {
    _cancel?.cancel();
    super.dispose();
  }

  bool _current(int epoch) => mounted && epoch == _epoch;

  Future<void> _fetch() async {
    final epoch = ++_epoch;
    _cancel?.cancel();
    final cancel = _cancel = CancelToken();
    final query = _query;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final PagedItems<T> page;
      if (widget.search case final search?) {
        final first = await search(query, 1, cancel);
        page = PagedItems<T>().append(first, idOf: widget.idOf);
      } else {
        page = PagedItems<T>(items: await widget.load!(cancel), hasMore: false);
      }
      if (!_current(epoch)) return;
      setState(() {
        _page = page;
        _shownQuery = query;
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
    final search = widget.search;
    if (search == null ||
        page == null ||
        _loading ||
        !page.hasMore ||
        page.loadingMore) {
      return;
    }
    final epoch = _epoch;
    setState(() => _page = page.loadingNext());
    try {
      final next = await search(_shownQuery, page.nextPage, _cancel!);
      if (!_current(epoch)) return;
      setState(() => _page = _page!.append(next, idOf: widget.idOf));
    } catch (error) {
      if (!_current(epoch)) return;
      setState(() => _page = _page!.failedNext(error));
    }
  }

  void _onSearch(String query) {
    if (query == _query) return;
    _query = query;
    _fetch();
  }

  void _pick(T? option) {
    setState(() => _draft = option == null ? null : widget.valueOf(option));
  }

  void _apply() {
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      Navigator.of(context).pop(FilterApplied<V?>(_draft));
    }
  }

  @override
  Widget build(BuildContext context) {
    final search = _paged
        ? Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: UmoSearchField(
              placeholder: widget.searchPlaceholder!,
              tone: UmoSearchFieldTone.sheet,
              onQuery: _onSearch,
            ),
          )
        : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UmoSheetHeader(title: widget.title),
        ?search,
        Flexible(child: _rows(context)),
        UmoSheetFooter(
          child: FilterSheetButton<V?>(
            draft: _draft,
            initial: widget.initial,
            initialCount: widget.initialCount,
            count: widget.count,
            showLabel: widget.showLabel,
            noMatchLabel: widget.noMatchLabel,
            fallbackLabel: widget.fallbackLabel,
            applyLabel: widget.applyLabel,
            onApply: _apply,
          ),
        ),
      ],
    );
  }

  Widget _rows(BuildContext context) {
    final l10n = context.l10n;
    final page = _page;
    final any = ChoiceListRow(
      title: widget.anyLabel,
      selected: _draft == null,
      onTap: () => _pick(null),
    );
    final notice = _error != null && !_loading
        ? Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: InlineNotice(
              lead: isOfflineError(_error)
                  ? l10n.noConnectionTitle
                  : l10n.errorTitle,
              actionLabel: l10n.tryAgain,
              onAction: _fetch,
            ),
          )
        : null;

    Widget stack(List<Widget> children) => SingleChildScrollView(
      controller: widget.controller,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );

    if (page == null) {
      return stack([
        any,
        if (notice != null)
          notice
        else
          _PlaceholderRows(
            rows: _paged ? 6 : 3,
            label: widget.loadingLabel ?? l10n.listLoadingA11y,
          ),
      ]);
    }

    if (page.items.isEmpty && !page.hasMore) {
      return stack([
        any,
        ?notice,
        if (_shownQuery.isNotEmpty)
          DimWhileLoading(
            loading: _loading,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  l10n.listNoResults(_shownQuery),
                  style: UmoType.metaTabular,
                ),
              ),
            ),
          ),
      ]);
    }

    return DimWhileLoading(
      loading: _loading,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        role: SemanticsRole.radioGroup,
        label: widget.title,
        child: PagedList<T>(
          key: ValueKey(_shownQuery),
          items: page.items,
          hasMore: page.hasMore,
          loadingMore: page.loadingMore,
          loadMoreError: page.loadMoreError,
          onLoadMore: _loadMore,
          controller: widget.controller,
          shrinkWrap: true,
          separated: false,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          header: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [?notice, any],
          ),
          itemBuilder: (context, item, index) {
            final value = widget.valueOf(item);
            return ChoiceListRow(
              title: widget.titleOf(item),
              selected: _draft != null && value == _draft,
              divider: true,
              onTap: () => _pick(item),
            );
          },
        ),
      ),
    );
  }
}

/// Placeholder radio rows (52 pt, a bar at varying widths) under one status
/// node while the choices load.
class _PlaceholderRows extends StatelessWidget {
  const _PlaceholderRows({required this.rows, required this.label});

  final int rows;
  final String label;

  static const _widths = [0.62, 0.48, 0.70, 0.55, 0.42, 0.66];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < rows; i++)
              DecoratedBox(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: UmoColors.hairline)),
                ),
                child: SizedBox(
                  height: 52,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 4),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: _widths[i % _widths.length],
                        child: const Skeleton(height: 14),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
