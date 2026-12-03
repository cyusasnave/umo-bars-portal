import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/text.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';

/// The picker's pinned secondary button ("New supplier", add icon): the
/// picker closes, then [onTap] runs once it has left the screen (one sheet
/// at a time), and what [onTap] returns is the picker's result, as if picked.
typedef PickerFooterAction<T> = ({
  String label,
  IconData icon,
  Future<T?> Function() onTap,
});

/// The chip on a row that can't be picked ("Out of stock", "Added").
typedef PickerRowChip = ({String label, ChipTone tone});

enum PickerRowSize {
  /// Canvas 3/5 pickers: rows from 56 pt, lines 2 pt apart.
  regular,

  /// Canvas 4 pickers (".row"): rows from 60 pt, lines 3 pt apart.
  tall,

  /// Canvas 5 filter lists (ListFilterLedger): rows from 52 pt.
  compact;

  double get minHeight => switch (this) {
    regular => 56,
    tall => 60,
    compact => 52,
  };
}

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
///
/// Canvas 4 additions:
/// - [loadAll] instead of [fetch]: an unpaged source (suppliers, accounts,
///   the product selection) read once when the sheet opens and searched on
///   the phone as you type, with [matches] (defaults to the title and
///   subtitle containing the query);
/// - [footerAction]: a full-width secondary button pinned under the rows
///   (4 16 34 16), see [PickerFooterAction];
/// - [disabledChipOf]: a row that can't be picked, at 50% with its chip
///   ("Out of stock" red), not tappable, still read ("…, Out of stock,
///   dimmed");
/// - [opensMore]: a trailing chevron on rows that lead to another picker (a
///   product with variants), opened by the caller after this one closes;
/// - [rowSize] [PickerRowSize.tall] for the Canvas 4 row height.
///
/// With [backLabel] (a list one step into another sheet, Canvas 5
/// ListFilterLedger) the header leads with a back chevron so named instead
/// of Close; Back closes the picker with null.
///
/// Canvas 5 additions (with [loadAll] only):
/// - [groupOf]: rows in sections under a caps header (the group's name,
///   read in its own case as a heading), 14 pt apart, rows 4 pt under their
///   header and in the order given; sections follow [groupOrder] (ties and
///   a null [groupOrder] keep first appearance), rows without a group go
///   last without a header. A search hides the sections it empties;
/// - [subtitleColorOf]: a subtitle's colour (a negative balance in #B91C1C);
/// - [subtitleSemanticsOf]: how screen readers say the subtitle ("Balance
///   minus RWF 96,000").
Future<T?> showPickerSheet<T>(
  BuildContext context, {
  required String title,
  required String searchPlaceholder,
  Future<Paged<T>> Function(String query, int page, CancelToken cancelToken)?
  fetch,
  Future<List<T>> Function(CancelToken cancelToken)? loadAll,
  bool Function(T item, String query)? matches,
  required String Function(T item) titleOf,
  String? Function(T item)? subtitleOf,
  bool Function(T item)? isSelected,
  Object? Function(T item)? idOf,
  String Function(String query)? noResults,
  String? emptyTitle,
  String? loadingLabel,
  PickerFooterAction<T>? footerAction,
  PickerRowChip? Function(T item)? disabledChipOf,
  bool Function(T item)? opensMore,
  PickerRowSize rowSize = PickerRowSize.regular,
  String? Function(T item)? groupOf,
  Comparator<String>? groupOrder,
  Color? Function(T item)? subtitleColorOf,
  String? Function(T item)? subtitleSemanticsOf,
  String? backLabel,
}) async {
  assert(
    (fetch == null) != (loadAll == null),
    'Pass exactly one of fetch or loadAll.',
  );
  assert(groupOf == null || loadAll != null, 'Groups need loadAll.');
  var footerTapped = false;
  BuildContext? sheetContext;
  final picked = await showUmoSheet<T>(
    context,
    title: title,
    backLabel: backLabel,
    onBack: backLabel == null
        ? null
        : () {
            final c = sheetContext;
            if (c != null && c.mounted) Navigator.pop(c);
          },
    footer: footerAction == null
        ? null
        : Builder(
            builder: (sheetContext) => UmoButton(
              label: footerAction.label,
              icon: footerAction.icon,
              kind: UmoButtonKind.secondary,
              onPressed: () {
                footerTapped = true;
                Navigator.pop(sheetContext);
              },
            ),
          ),
    footerPadding: const EdgeInsets.fromLTRB(16, 4, 16, 34),
    builder: (context, controller) {
      sheetContext = context;
      return _PickerBody<T>(
        controller: controller,
        searchPlaceholder: searchPlaceholder,
        fetch: fetch,
        loadAll: loadAll,
        matches:
            matches ??
            (item, query) =>
                matchesSearch(query, [titleOf(item), subtitleOf?.call(item)]),
        titleOf: titleOf,
        subtitleOf: subtitleOf,
        isSelected: isSelected,
        idOf: idOf,
        noResults: noResults,
        emptyTitle: emptyTitle,
        loadingLabel: loadingLabel,
        hasFooter: footerAction != null,
        disabledChipOf: disabledChipOf,
        opensMore: opensMore,
        rowSize: rowSize,
        groupOf: groupOf,
        groupOrder: groupOrder,
        subtitleColorOf: subtitleColorOf,
        subtitleSemanticsOf: subtitleSemanticsOf,
      );
    },
  );
  if (!footerTapped || footerAction == null) return picked;
  await umoSheetsClosed();
  if (!context.mounted) return null;
  return footerAction.onTap();
}

class _PickerBody<T> extends StatefulWidget {
  const _PickerBody({
    required this.controller,
    required this.searchPlaceholder,
    required this.fetch,
    required this.loadAll,
    required this.matches,
    required this.hasFooter,
    required this.disabledChipOf,
    required this.opensMore,
    required this.rowSize,
    required this.titleOf,
    required this.subtitleOf,
    required this.isSelected,
    required this.idOf,
    required this.noResults,
    required this.emptyTitle,
    required this.loadingLabel,
    required this.groupOf,
    required this.groupOrder,
    required this.subtitleColorOf,
    required this.subtitleSemanticsOf,
  });

  final ScrollController controller;
  final String searchPlaceholder;
  final Future<Paged<T>> Function(String, int, CancelToken)? fetch;
  final Future<List<T>> Function(CancelToken)? loadAll;
  final bool Function(T item, String query) matches;
  final bool hasFooter;
  final PickerRowChip? Function(T item)? disabledChipOf;
  final bool Function(T item)? opensMore;
  final PickerRowSize rowSize;
  final String Function(T item) titleOf;
  final String? Function(T item)? subtitleOf;
  final bool Function(T item)? isSelected;
  final Object? Function(T item)? idOf;
  final String Function(String query)? noResults;
  final String? emptyTitle;
  final String? loadingLabel;
  final String? Function(T item)? groupOf;
  final Comparator<String>? groupOrder;
  final Color? Function(T item)? subtitleColorOf;
  final String? Function(T item)? subtitleSemanticsOf;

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

  /// [_PickerBody.loadAll]'s answer, searched as you type.
  List<T>? _all;

  bool get _local => widget.loadAll != null;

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
    if (_local) {
      try {
        final all = await widget.loadAll!(cancel);
        if (!_current(epoch)) return;
        setState(() {
          _all = all;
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
      return;
    }
    try {
      final first = await widget.fetch!(query, 1, cancel);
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
    if (_local ||
        page == null ||
        _loading ||
        !page.hasMore ||
        page.loadingMore) {
      return;
    }
    final epoch = _epoch;
    setState(() => _page = page.loadingNext());
    try {
      final next = await widget.fetch!(_shownQuery, page.nextPage, _cancel!);
      if (!_current(epoch)) return;
      setState(() => _page = _page!.append(next, idOf: widget.idOf));
    } catch (error) {
      if (!_current(epoch)) return;
      setState(() => _page = _page!.failedNext(error));
    }
  }

  void _search(String query) {
    _query = query;
    if (_local) {
      setState(() {});
      return;
    }
    _load();
  }

  /// The local list as a single page for the shared states below.
  PagedItems<T>? get _localPage {
    final all = _all;
    if (all == null) return null;
    final rows = [
      for (final item in all)
        if (widget.matches(item, _query)) item,
    ];
    return PagedItems<T>(items: rows, hasMore: false);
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
            debounce: _local
                ? Duration.zero
                : const Duration(milliseconds: 300),
            onQuery: _search,
          ),
        ),
        Expanded(child: _body(context)),
      ],
    );
  }

  Widget _body(BuildContext context) {
    final l10n = context.l10n;
    final bottom = widget.hasFooter ? 8.0 : umoSheetBottomMargin(context);
    final page = _local ? _localPage : _page;
    final shownQuery = _local ? _query : _shownQuery;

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
      final query = shownQuery;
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

    final size = widget.rowSize;
    if (widget.groupOf != null) {
      return DimWhileLoading(
        loading: _loading,
        child: _grouped(page.items, shownQuery, notice, bottom, size),
      );
    }
    return DimWhileLoading(
      loading: _loading,
      child: PagedList<T>(
        key: ValueKey(shownQuery),
        items: page.items,
        hasMore: page.hasMore,
        loadingMore: page.loadingMore,
        loadMoreError: page.loadMoreError,
        onLoadMore: _loadMore,
        controller: widget.controller,
        separated: false,
        padding: EdgeInsets.only(top: 4, bottom: bottom),
        header: notice,
        itemBuilder: (context, item, index) =>
            _row(context, item, divider: index > 0, size: size),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    T item, {
    required bool divider,
    required PickerRowSize size,
  }) {
    final chip = widget.disabledChipOf?.call(item);
    return _PickerRow(
      title: widget.titleOf(item),
      subtitle: widget.subtitleOf?.call(item),
      subtitleColor: widget.subtitleColorOf?.call(item),
      subtitleSemantics: widget.subtitleSemanticsOf?.call(item),
      selected: widget.isSelected?.call(item),
      divider: divider,
      chip: chip,
      chevron: widget.opensMore?.call(item) ?? false,
      size: size,
      onTap: chip != null ? null : () => Navigator.pop(context, item),
    );
  }

  /// [items] in sections (Canvas 5 pickers): `.sbody` gap 14, padding-top 8;
  /// each section a caps header and, 4 pt under it, its rows with
  /// hairlines between them.
  Widget _grouped(
    List<T> items,
    String query,
    Widget? notice,
    double bottom,
    PickerRowSize size,
  ) {
    final groupOf = widget.groupOf!;
    final sections = <String?, List<T>>{};
    for (final item in items) {
      final group = groupOf(item)?.trim();
      sections
          .putIfAbsent(group == null || group.isEmpty ? null : group, () => [])
          .add(item);
    }
    final seen = sections.keys.toList();
    final keys = [...seen]
      ..sort((a, b) {
        if (a == null || b == null) {
          return a == b ? 0 : (a == null ? 1 : -1);
        }
        final byOrder = widget.groupOrder?.call(a, b) ?? 0;
        return byOrder != 0 ? byOrder : seen.indexOf(a) - seen.indexOf(b);
      });
    final entries = <_GroupEntry<T>>[
      for (var s = 0; s < keys.length; s++) ...[
        if (keys[s] != null) _GroupEntry.header(keys[s]!, gap: s == 0 ? 0 : 14),
        for (final (i, item) in sections[keys[s]]!.indexed)
          _GroupEntry.row(
            item,
            divider: i > 0,
            // The header-less section (last) keeps the gap above its rows.
            gap: keys[s] == null && i == 0 && s > 0 ? 14 : 0,
          ),
      ],
    ];
    final leading = notice == null ? 0 : 1;
    return ListView.builder(
      key: ValueKey(query),
      controller: widget.controller,
      padding: EdgeInsets.only(top: 8, bottom: bottom),
      itemCount: entries.length + leading,
      itemBuilder: (context, index) {
        if (index < leading) return notice;
        final entry = entries[index - leading];
        if (entry.header case final title?) {
          return Padding(
            padding: EdgeInsets.fromLTRB(16, entry.gap, 16, 4),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 22),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: UmoSectionHeader(
                  title,
                  caps: true,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
              ),
            ),
          );
        }
        final row = _row(
          context,
          entry.item as T,
          divider: entry.divider,
          size: size,
        );
        return entry.gap == 0
            ? row
            : Padding(
                padding: EdgeInsets.only(top: entry.gap),
                child: row,
              );
      },
    );
  }
}

/// One line of a grouped picker: a section [header] or a row of [item].
class _GroupEntry<T> {
  _GroupEntry.header(String this.header, {required this.gap})
    : item = null,
      divider = false;

  _GroupEntry.row(T this.item, {required this.divider, required this.gap})
    : header = null;

  final String? header;
  final T? item;
  final bool divider;

  /// The space above it: 14 pt between sections.
  final double gap;
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.divider,
    required this.onTap,
    this.subtitleColor,
    this.subtitleSemantics,
    this.chip,
    this.chevron = false,
    this.size = PickerRowSize.regular,
  });

  final String title;
  final String? subtitle;
  final Color? subtitleColor;
  final String? subtitleSemantics;

  /// Null when the picker has no current value.
  final bool? selected;
  final bool divider;

  /// Null for a row that can't be picked (it has a [chip]).
  final VoidCallback? onTap;
  final PickerRowChip? chip;
  final bool chevron;
  final PickerRowSize size;

  @override
  Widget build(BuildContext context) {
    final chip = this.chip;
    final large = umoLargeText(context);
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: size == PickerRowSize.tall ? 3 : 2,
      children: [
        Text(title, style: UmoType.bodyStrong),
        if (subtitle != null)
          Text(
            subtitle!,
            style: subtitleColor == null
                ? UmoType.metaTabular
                : UmoType.metaTabular.copyWith(color: subtitleColor),
          ),
        if (chip != null && large)
          StatusChip(label: chip.label, tone: chip.tone),
      ],
    );
    Widget content = Row(
      spacing: 12,
      children: [
        Expanded(child: texts),
        if (selected == true)
          const Icon(Symbols.check_rounded, size: 22, color: UmoColors.primary),
        if (chip != null && !large)
          StatusChip(label: chip.label, tone: chip.tone),
        if (chevron) const UmoChevron(),
      ],
    );
    if (chip != null) content = Opacity(opacity: 0.5, child: content);
    final row = Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      haptic: UmoHaptic.selection,
      button: selected == null,
      checked: selected,
      inMutuallyExclusiveGroup: selected == null ? null : true,
      semanticLabel: [
        title,
        ?(subtitleSemantics ?? subtitle),
        ?chip?.label,
      ].join(', '),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: size.minHeight),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 10, 10),
          child: content,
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
