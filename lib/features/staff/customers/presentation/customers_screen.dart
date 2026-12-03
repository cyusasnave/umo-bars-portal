import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/filter_bar.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/staff/customers/application/customers_controller.dart';
import 'package:umo_bars_portal/features/staff/customers/presentation/customer_export.dart';
import 'package:umo_bars_portal/features/staff/customers/presentation/customer_filter_sheet.dart';
import 'package:umo_bars_portal/features/staff/customers/presentation/customer_row.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/owner_rows.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_text.dart';

/// The Customers tab root (Routes.staffCustomers, Canvas 8): Export
/// (EXPORT, only with rows), the search, the filter button with its applied
/// chips, and one row per owner (records grouped by `accountId`, newest
/// first) with the owner count once the last page is in. A row pushes the
/// details. No "Customer since" period: the service can't filter by date
/// (owner decision 2). Search, filters and scroll stay while details are
/// pushed and across tab switches.
class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  late final TextEditingController _search = TextEditingController(
    text: ref.read(staffCustomersListProvider).query.search,
  );

  /// The query of the rows on screen: while a new one loads the old rows
  /// stay dimmed, and their empty card follows them.
  CustomersQuery? _shown;
  bool _inFlow = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  CustomersController get _list =>
      ref.read(staffCustomersListProvider.notifier);

  Future<void> _flow(Future<void> Function() run) async {
    if (_inFlow) return;
    _inFlow = true;
    try {
      await run();
    } finally {
      _inFlow = false;
    }
  }

  void _openFilters() => unawaited(
    _flow(() async {
      final state = ref.read(staffCustomersListProvider);
      final picked = await showCustomerFilterSheet(
        context,
        applied: state.query,
        appliedCount: state.dimmed || state.page == null ? null : state.total,
      );
      if (!mounted || picked == null) return;
      _list.applyFilters(status: picked.status, currency: picked.currency);
    }),
  );

  void _export(BuildContext button) =>
      unawaited(_flow(() => exportCustomers(button, ref)));

  void _clearAll() {
    _search.clear();
    FocusScope.of(context).unfocus();
    _list.clearAll();
  }

  void _open(OwnerRow row) {
    if (row.accountId.isEmpty) return;
    unawaited(context.push(Routes.staffCustomer(row.accountId), extra: row));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(staffCustomersListProvider);
    final query = state.query;
    final canExport =
        ref.watch(allowsProvider(StaffGates.customersExport)) == true;
    final hasRows = !state.showSkeleton && !state.showError && !state.isEmpty;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final chips = [
      if (query.status case final status?)
        (
          label: enumLabel(status),
          remove: () => _list.applyFilters(currency: query.currency),
        ),
      if (query.currency case final currency?)
        (
          label: currency,
          remove: () => _list.applyFilters(status: query.status),
        ),
    ];

    return TabRootScaffold.slivers(
      title: l10n.tabCustomers,
      // Export's 48 pt box starts 2 pt above its drawing at y 118. Without
      // the Export row (no period button, owner decision 2) the search
      // drawing starts at y 124.
      contentTop: canExport ? 62 : 68,
      onRefresh: _list.reload,
      header: [
        if (canExport) ...[
          SliverToBoxAdapter(
            child: SizedBox(
              height: 48,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AnimatedSwitcher(
                  duration: UmoMotion.reduced(context)
                      ? Duration.zero
                      : UmoMotion.select,
                  switchInCurve: UmoMotion.ease,
                  switchOutCurve: UmoMotion.easeIn,
                  child: hasRows
                      ? _ExportButton(
                          key: const ValueKey('export'),
                          label: l10n.staffCustomersExport,
                          onTap: _export,
                        )
                      : const SizedBox(key: ValueKey('none')),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 4)),
        ],
        SliverToBoxAdapter(
          child: Row(
            spacing: 4,
            children: [
              Expanded(
                child: UmoSearchField(
                  controller: _search,
                  placeholder: l10n.staffCustomersSearch,
                  clearLabel: l10n.clearSearch,
                  onQuery: _list.search,
                ),
              ),
              // The 44 pt square sits in a 48 pt box; nudged 2 pt out so it
              // ends on the 16 pt margin as drawn.
              Transform.translate(
                offset: Offset(rtl ? -2 : 2, 0),
                child: FilterButton(
                  count: query.filterCount,
                  onTap: _openFilters,
                  semanticLabel: query.filterCount > 0
                      ? l10n.filterButtonCountA11y(query.filterCount)
                      : l10n.filterButtonA11y,
                ),
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(
          child: _AppliedChips(
            filters: [
              for (final chip in chips)
                AppliedFilter(
                  label: chip.label,
                  semanticLabel: l10n.removeFilterA11y(chip.label),
                  onRemove: chip.remove,
                ),
            ],
          ),
        ),
        // 12 pt from the search drawing to the card, 10 from the chips'
        // 48 pt boxes; follows the chips as they close.
        SliverToBoxAdapter(
          child: AnimatedContainer(
            duration: UmoMotion.reduced(context)
                ? Duration.zero
                : UmoMotion.expand,
            curve: UmoMotion.ease,
            height: chips.isEmpty ? 12 : 10,
          ),
        ),
      ],
      body: _body(state),
    );
  }

  List<Widget> _body(PagedState<CustomerRecord, CustomersQuery> state) {
    if (!state.allowed) return const [];
    final l10n = context.l10n;
    void retry() => unawaited(_list.refresh());

    if (state.showSkeleton) {
      return [
        SliverToBoxAdapter(
          child: ListSkeleton(
            label: l10n.staffCustomersLoadingA11y,
            rows: 6,
            avatar: true,
            trailing: false,
          ),
        ),
      ];
    }
    if (state.showError) {
      return [
        SliverToBoxAdapter(
          child: _FadeIn(
            key: ValueKey(('error', state.offline)),
            child: state.offline
                ? ErrorStateView(
                    error: state.error!,
                    onRetry: retry,
                    variant: StateCardVariant.list,
                  )
                : StateCard(
                    variant: StateCardVariant.list,
                    liveRegion: true,
                    icon: Symbols.cloud_off_rounded,
                    iconColor: UmoColors.danger,
                    title: l10n.staffCustomersErrorTitle,
                    body: l10n.staffCustomersErrorBody,
                    actionIcon: Symbols.refresh_rounded,
                    actionLabel: l10n.tryAgain,
                    onAction: retry,
                  ),
          ),
        ),
      ];
    }

    if (!state.dimmed) _shown = state.query;
    final shown = _shown ?? state.query;
    final page = state.page!;
    final rows = customerRowsOf(page.items);
    final scope = ref.watch(staffScopeProvider);

    final slivers = <Widget>[
      if (state.refreshError != null)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _FadeIn(
              child: InlineNotice(
                lead: isOfflineError(state.refreshError)
                    ? l10n.listRefreshOfflineLead
                    : l10n.listRefreshFailedLead,
                body: l10n.listRefreshStaleBody,
                actionLabel: l10n.tryAgain,
                onAction: retry,
              ),
            ),
          ),
        ),
    ];

    if (rows.isEmpty && !page.hasMore) {
      slivers.add(
        SliverToBoxAdapter(
          child: DimWhileLoading(
            loading: state.dimmed,
            child: _emptyCard(shown),
          ),
        ),
      );
      return slivers;
    }

    final ended = !page.hasMore && !page.loadingMore && !state.dimmed;
    slivers.add(
      PagedCardSliver<OwnerRow>(
        key: ValueKey(('rows', scope)),
        page: PagedItems(
          items: rows,
          nextPage: page.nextPage,
          hasMore: page.hasMore,
          total: page.total,
          loadingMore: page.loadingMore,
          loadMoreError: page.loadMoreError,
        ),
        dimmed: state.dimmed,
        onLoadMore: () => unawaited(_list.loadMore()),
        onRetry: () => unawaited(_list.retryMore()),
        itemBuilder: (context, row, _) => CustomerRow(
          key: ValueKey(
            row.accountId.isEmpty ? row.records.first.id : row.accountId,
          ),
          row: row,
          onTap: () => _open(row),
        ),
      ),
    );
    if (ended) {
      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 14 + 2, bottom: 8),
            child: Text(
              l10n.staffCustomersCount(rows.length),
              textAlign: TextAlign.center,
              style: UmoType.footnote.copyWith(
                color: UmoColors.textTertiary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      );
    }
    return slivers;
  }

  /// A search or filter that matched nothing offers to clear them; with
  /// neither, there are no customers at all.
  Widget _emptyCard(CustomersQuery shown) {
    final l10n = context.l10n;
    if (shown.isPlain) {
      return _FadeIn(
        key: const ValueKey('empty'),
        child: StateCard(
          variant: StateCardVariant.list,
          liveRegion: true,
          icon: Symbols.groups_rounded,
          title: l10n.staffCustomersEmptyTitle,
        ),
      );
    }
    return _FadeIn(
      key: ValueKey(('no-match', shown)),
      child: StateCard(
        variant: StateCardVariant.list,
        liveRegion: true,
        icon: Symbols.search_off_rounded,
        title: shown.search.isEmpty
            ? l10n.staffCustomersNoMatch
            : l10n.listNoResults(shown.search),
        actionLabel: l10n.staffCustomersClearSearchFilters,
        onAction: _clearAll,
      ),
    );
  }
}

/// `ios_share` 24 #2563EB at the end of a 48 pt target, where the board's
/// 44 pt box (hanging 10 pt into the gutter) puts the glyph. Pressed 0.94.
class _ExportButton extends StatelessWidget {
  const _ExportButton({super.key, required this.label, required this.onTap});

  final String label;
  final ValueChanged<BuildContext> onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => onTap(context),
      scale: 0.94,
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

/// Canvas 8's applied chips (`.gchip`, status then currency) without the
/// shared row's "Clear all" link, which the board doesn't draw: 40 pt r10
/// #EFF6FF with a 1 pt #BFDBFE ring, 15/20 600 #1D4ED8 and 'close' 18, in
/// 48 pt targets. Opens and closes with the list's expand motion.
class _AppliedChips extends StatelessWidget {
  const _AppliedChips({required this.filters});

  final List<AppliedFilter> filters;

  static const _ring = Color(0xFFBFDBFE);

  @override
  Widget build(BuildContext context) {
    final style = UmoType.compactButton.copyWith(
      color: UmoColors.primaryPressed,
    );
    return AnimatedSize(
      duration: UmoMotion.reduced(context) ? Duration.zero : UmoMotion.expand,
      curve: UmoMotion.ease,
      alignment: Alignment.topCenter,
      child: filters.isEmpty
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: 8,
                  children: [
                    for (final f in filters)
                      Pressable(
                        onTap: f.onRemove,
                        haptic: UmoHaptic.selection,
                        semanticLabel: f.semanticLabel,
                        excludeSemantics: true,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 40),
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              12,
                              4,
                              8,
                              4,
                            ),
                            decoration: BoxDecoration(
                              color: UmoColors.primarySubtle,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            foregroundDecoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: _ring),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 4,
                              children: [
                                Flexible(child: Text(f.label, style: style)),
                                const Icon(
                                  Symbols.close_rounded,
                                  size: 18,
                                  color: UmoColors.primaryPressed,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// State cards fade in over 150 ms; at once under Reduce Motion. Key it by
/// what it shows so a new card fades in again.
class _FadeIn extends StatelessWidget {
  const _FadeIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (UmoMotion.reduced(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: UmoMotion.select,
      curve: UmoMotion.ease,
      builder: (context, t, child) => Opacity(opacity: t, child: child),
      child: child,
    );
  }
}
