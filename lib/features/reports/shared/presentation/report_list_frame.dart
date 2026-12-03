import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/filter_bar.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_states.dart';

export 'package:umo_bars_portal/core/widgets/filter_bar.dart'
    show AppliedFilter;

/// Where a report's filter button sits.
enum ReportControlsLayout {
  /// The lists (Inventory report, Business loans, Client loans, Charged
  /// loans, General ledger, Transactions): the period at the left and Export
  /// at the right, then the search with the filter button 8 pt after it.
  list,

  /// The statements and Trial balance: one row, the period (flex), the
  /// filter button, Export; no search.
  inline,
}

/// The block under a report's large title (Canvas 6 boards): the period
/// button, Export (`ios_share` 24 blue, its glyph on the 16 pt margin),
/// the search, the filter button with its count badge, and the applied
/// filter chips ("Year: 2026"), each "Key: value" and removed with a tap.
/// Every control is a 48 pt box around its 44 pt drawing, so the gaps are
/// set for the boards' spacing: 8 pt under the title, 8 between the period
/// and the search, 14 to the chips, and 14 from the last control to the
/// block under it (place nothing else between).
///
/// [onExport] null hides Export (no EXPORT, no rows, rows dimmed); it gets
/// the button's own context for the iPad share popover. [filterCount] null
/// hides the filter button; [search] null hides the search (inline
/// layout). [showClearAll] keeps "Clear all" after the chips (the two-
/// filter screens); single-filter lists leave it off.
class ReportControls extends StatelessWidget {
  const ReportControls({
    super.key,
    required this.period,
    this.layout = ReportControlsLayout.list,
    this.exportLabel,
    this.onExport,
    this.search,
    this.filterCount,
    this.onFilter,
    this.filters = const [],
    this.onClearFilters,
    this.showClearAll = false,
    this.topGap = 6,
  });

  /// The period button, usually a `ReportPeriodButton`.
  final Widget period;
  final ReportControlsLayout layout;
  final String? exportLabel;
  final ValueChanged<BuildContext>? onExport;
  final ReportSearch? search;
  final int? filterCount;
  final VoidCallback? onFilter;
  final List<AppliedFilter> filters;
  final VoidCallback? onClearFilters;
  final bool showClearAll;

  /// Space above the period box: 6 under a title (8 to its drawing); the
  /// Transactions board, under its subtitle, passes 8.
  final double topGap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final count = filterCount;
    final onExport = this.onExport;
    final search = this.search;
    final inline = layout == ReportControlsLayout.inline;
    final duration = UmoMotion.reduced(context)
        ? Duration.zero
        : UmoMotion.expand;

    final export = _Swap(
      child: onExport == null
          ? null
          : _ExportButton(label: exportLabel ?? '', onTap: onExport),
    );
    final filter = count == null
        ? null
        : FilterButton(
            count: count,
            onTap: onFilter ?? () {},
            semanticLabel: count > 0
                ? l10n.filterButtonCountA11y(count)
                : l10n.filterButtonA11y,
          );

    final Widget periodRow;
    if (inline) {
      // The board's filter square sits 8 pt before Export's 44 pt box,
      // whose glyph ends on the margin: nudged over Export's spare width.
      periodRow = Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: period,
            ),
          ),
          if (filter != null)
            Transform.translate(
              offset: Offset((onExport == null ? 2 : 8) * (rtl ? -1 : 1), 0),
              child: filter,
            ),
          export,
        ],
      );
    } else {
      periodRow = Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: period,
            ),
          ),
          export,
        ],
      );
    }

    final chips = AppliedFilterChips(
      padding: EdgeInsets.only(top: inline ? 6 : 8),
      showClearAll: showClearAll,
      onClearAll: onClearFilters ?? () {},
      filters: filters,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: topGap),
        periodRow,
        if (!inline && search != null) ...[
          const SizedBox(height: 4),
          Row(
            spacing: filter == null ? 0 : 4,
            children: [
              Expanded(
                child: UmoSearchField(
                  controller: search.controller,
                  placeholder: search.placeholder,
                  clearLabel: l10n.clearSearch,
                  onQuery: search.onQuery,
                ),
              ),
              if (filter != null)
                // The 44 pt square ends on the 16 pt margin, as drawn.
                Transform.translate(
                  offset: Offset(rtl ? -2 : 2, 0),
                  child: filter,
                ),
            ],
          ),
        ],
        chips,
        AnimatedContainer(
          duration: duration,
          curve: UmoMotion.ease,
          height: filters.isEmpty ? (inline ? 10 : 12) : 10,
        ),
      ],
    );
  }
}

/// A report list's search field: its [controller] (kept by the screen so an
/// empty card can clear it), [placeholder] ("Search ledgers") and [onQuery]
/// (300 ms after typing stops, trimmed).
@immutable
class ReportSearch {
  const ReportSearch({
    required this.controller,
    required this.placeholder,
    required this.onQuery,
  });

  final TextEditingController controller;
  final String placeholder;
  final ValueChanged<String> onQuery;
}

/// Export comes and goes with a 150 ms fade, keeping the row's height.
class _Swap extends StatelessWidget {
  const _Swap({required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final child = this.child;
    return AnimatedSwitcher(
      duration: UmoMotion.reduced(context) ? Duration.zero : UmoMotion.select,
      switchInCurve: UmoMotion.ease,
      switchOutCurve: UmoMotion.easeIn,
      child: child == null
          ? const SizedBox(key: ValueKey('none'), height: 48)
          : KeyedSubtree(key: const ValueKey('export'), child: child),
    );
  }
}

/// `ios_share` 24 #2563EB (".ibtn"): the board's 44 pt box hangs 10 pt into
/// the gutter so the glyph ends on the margin; here the glyph sits at the
/// end of a 48 pt target inside the margin, in the same place. Pressed
/// 0.95, a light haptic. Reads the export sheet's title.
class _ExportButton extends StatelessWidget {
  const _ExportButton({required this.label, required this.onTap});

  final String label;
  final ValueChanged<BuildContext> onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => onTap(context),
      scale: 0.95,
      haptic: UmoHaptic.light,
      semanticLabel: label,
      excludeSemantics: true,
      child: const SizedBox.square(
        dimension: 48,
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Icon(
            Symbols.ios_share_rounded,
            size: 24,
            color: UmoColors.primary,
          ),
        ),
      ),
    );
  }
}

/// A Canvas 6 report list (Inventory report, Business loans, Client loans,
/// Charged loans, General ledger, Transactions) on [PushedScaffold.slivers]
/// with the tab bar kept: large [title] collapsing into the bar (with
/// [subtitle] under it), [backLabel] ("Back to Reports"), pull to refresh,
/// [top] (Charged loans' tabs) then the [ReportControls] block, then the
/// body, every block 14 pt apart:
///
/// - first load (and a business switch): the board's skeleton card
///   ([loadingLabel]); summary and Export hidden;
/// - page 1 failed: the offline or couldn't-load card with Try again;
/// - a failed refresh with rows on screen: the "Couldn't refresh" notice;
/// - [summary] (built from page 1's metadata: totals only from the API)
///   once page 1 has arrived, also over an empty result, dimmed with the
///   rows;
/// - the rows in one card ([itemBuilder]), 20 a page with "Loading more" /
///   "Couldn't load more · Retry", dimmed to 70% while a new query loads;
/// - [countText] of `totalElements` under the card once every page is in
///   ("5 movements");
/// - no rows: [emptyBuilder] for the query of the rows on screen (use
///   `ReportEmptyCard`), dimmed while a newer query loads.
///
/// Export shows only when [canExport] (the EXPORT gate) and page 1 has rows
/// and isn't dimmed; [onExport] gets the button's context.
class ReportListFrame<T, Q> extends ConsumerStatefulWidget {
  const ReportListFrame({
    super.key,
    required this.title,
    required this.backLabel,
    required this.state,
    required this.period,
    required this.loadingLabel,
    required this.itemBuilder,
    required this.emptyBuilder,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onRetryMore,
    this.subtitle,
    this.subtitleGap = 6,
    this.actions = const [],
    this.top,
    this.search,
    this.filterCount,
    this.onFilter,
    this.filters = const [],
    this.onClearFilters,
    this.showClearAll = false,
    this.canExport = false,
    this.exportLabel,
    this.onExport,
    this.summary,
    this.persistentSummary,
    this.countText,
    this.errorTitle,
    this.skeletonRows = 5,
    this.controlsTopGap = 6,
  });

  final String title;
  final String? subtitle;
  final double subtitleGap;
  final String backLabel;
  final List<Widget> actions;
  final PagedState<T, Q> state;

  /// The period button, usually a `ReportPeriodButton`.
  final Widget period;
  final String loadingLabel;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// The empty card for [Q], the query of the rows on screen.
  final Widget Function(BuildContext context, Q shown) emptyBuilder;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final VoidCallback onRetryMore;
  final Widget? top;
  final ReportSearch? search;
  final int? filterCount;
  final VoidCallback? onFilter;
  final List<AppliedFilter> filters;
  final VoidCallback? onClearFilters;
  final bool showClearAll;
  final bool canExport;
  final String? exportLabel;
  final ValueChanged<BuildContext>? onExport;

  /// Built once page 1 is in, from `state.metadata`; null for none.
  final Widget? Function(BuildContext context, PagedState<T, Q> state)? summary;

  /// Like [summary] but also shown over the skeleton and the error card, in
  /// place of [summary] once page 1 is in (Client loans' Charged loans row).
  final Widget? Function(BuildContext context, PagedState<T, Q> state)?
  persistentSummary;

  /// "5 movements" for `totalElements`.
  final String Function(int total)? countText;
  final String? errorTitle;
  final int skeletonRows;
  final double controlsTopGap;

  @override
  ConsumerState<ReportListFrame<T, Q>> createState() =>
      _ReportListFrameState<T, Q>();
}

class _ReportListFrameState<T, Q> extends ConsumerState<ReportListFrame<T, Q>> {
  /// The query of the rows on screen: while a new one loads, the dimmed
  /// rows' empty card follows them.
  Q? _shown;

  @override
  Widget build(BuildContext context) {
    ref.listen(activeBusinessIdProvider, (previous, next) {
      if (previous != next) setState(() => _shown = null);
    });
    final businessId = ref.watch(activeBusinessIdProvider);
    final state = widget.state;
    final page = state.page;
    final onExport = widget.onExport;
    final exportVisible =
        widget.canExport &&
        onExport != null &&
        page != null &&
        page.items.isNotEmpty &&
        !state.dimmed;

    final controls = ReportControls(
      period: widget.period,
      topGap: widget.top == null ? widget.controlsTopGap : 4,
      exportLabel: widget.exportLabel,
      onExport: exportVisible ? onExport : null,
      search: widget.search,
      filterCount: widget.filterCount,
      onFilter: widget.onFilter,
      filters: widget.filters,
      onClearFilters: widget.onClearFilters,
      showClearAll: widget.showClearAll,
    );

    return PushedScaffold.slivers(
      title: widget.title,
      subtitle: widget.subtitle,
      subtitleGap: widget.subtitleGap,
      backLabel: widget.backLabel,
      spacing: 0,
      actions: widget.actions,
      onRefresh: widget.onRefresh,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.top case final top?) ...[
                const SizedBox(height: 12),
                top,
              ],
              controls,
            ],
          ),
        ),
        SliverMainAxisGroup(slivers: _body(context, businessId)),
      ],
    );
  }

  List<Widget> _body(BuildContext context, String? businessId) {
    final state = widget.state;
    if (!state.allowed) return const [];
    void retry() => unawaited(widget.onRefresh());
    Widget gap(Widget child) =>
        Padding(padding: const EdgeInsets.only(bottom: 14), child: child);
    final pinned = widget.persistentSummary?.call(context, state);

    if (state.showSkeleton) {
      return [
        if (pinned != null) SliverToBoxAdapter(child: gap(pinned)),
        SliverToBoxAdapter(
          child: ReportSkeleton(
            label: widget.loadingLabel,
            rows: widget.skeletonRows,
          ),
        ),
      ];
    }
    if (state.showError) {
      return [
        if (pinned != null) SliverToBoxAdapter(child: gap(pinned)),
        SliverToBoxAdapter(
          child: ReportErrorCard(
            error: state.error!,
            onRetry: retry,
            errorTitle: widget.errorTitle,
          ),
        ),
      ];
    }

    final page = state.page!;
    if (!state.dimmed) _shown = state.query;
    final shown = _shown ?? state.query;

    final summary = pinned ?? widget.summary?.call(context, state);
    final slivers = <Widget>[
      if (state.refreshError != null)
        SliverToBoxAdapter(
          child: gap(
            ReportRefreshNotice(offline: state.offline, onRetry: retry),
          ),
        ),
      if (summary != null)
        SliverToBoxAdapter(
          child: gap(DimWhileLoading(loading: state.dimmed, child: summary)),
        ),
    ];

    if (page.items.isEmpty && !page.hasMore) {
      slivers.add(
        SliverToBoxAdapter(
          child: DimWhileLoading(
            loading: state.dimmed,
            child: widget.emptyBuilder(context, shown),
          ),
        ),
      );
      return slivers;
    }

    slivers.add(
      PagedCardSliver<T>(
        key: ValueKey(('rows', businessId)),
        page: page,
        dimmed: state.dimmed,
        footerGap: 14,
        onLoadMore: widget.onLoadMore,
        onRetry: widget.onRetryMore,
        itemBuilder: widget.itemBuilder,
      ),
    );
    final total = page.total;
    final countText = widget.countText;
    if (countText != null &&
        total != null &&
        !page.hasMore &&
        !page.loadingMore &&
        page.loadMoreError == null) {
      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 14),
            child: DimWhileLoading(
              loading: state.dimmed,
              child: ListEndCount(countText(total)),
            ),
          ),
        ),
      );
    }
    return slivers;
  }
}

/// Scrolls a report screen back to the top after its period, filter or
/// search changed (Reduce Motion: at once). Pass the screen's context.
void scrollReportToTop(BuildContext context) {
  final controller = PrimaryScrollController.maybeOf(context);
  if (controller == null) return;
  final reduced = UmoMotion.reduced(context);
  for (final position in controller.positions.toList()) {
    if (!position.hasPixels || position.pixels <= position.minScrollExtent) {
      continue;
    }
    if (reduced) {
      position.jumpTo(position.minScrollExtent);
    } else {
      unawaited(
        position.animateTo(
          position.minScrollExtent,
          duration: UmoMotion.push,
          curve: UmoMotion.ease,
        ),
      );
    }
  }
}
