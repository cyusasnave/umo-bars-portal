import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_picker_sheet.dart';
import 'package:umo_bars_portal/core/widgets/filter_bar.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/text_tabs.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/features/inventory/purchases/application/purchase_commands.dart';
import 'package:umo_bars_portal/features/inventory/purchases/application/purchase_filters.dart';
import 'package:umo_bars_portal/features/inventory/purchases/application/purchases_export.dart';
import 'package:umo_bars_portal/features/inventory/purchases/application/purchases_lists.dart';
import 'package:umo_bars_portal/features/inventory/purchases/presentation/draft_sheet.dart';
import 'package:umo_bars_portal/features/inventory/purchases/presentation/purchase_rows.dart';
import 'package:umo_bars_portal/features/inventory/purchases/presentation/purchases_filter_sheet.dart';
import 'package:umo_bars_portal/features/inventory/purchases/presentation/purchases_states.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/purchase_models.dart';

/// Purchases and Pending from app (`Routes.purchases`, `?tab=pending`),
/// pushed in the Inventory branch with the tab bar kept (Canvas 4).
///
/// - Bar: back to Inventory; Suppliers (READ) and New purchase (CREATE).
/// - Purchases tab: the period (This week by default) with Export (EXPORT,
///   rows only), the search with the filter button and applied chips, the
///   rows (supplier · total, "PUV-45 · Sat 28/11 · Cash" + return chip,
///   items line). A row opens the details.
/// - Pending tab (amber count badge from the global count): its own
///   "Received between" period (All by default) and search; a row opens the
///   pending purchase sheet (Complete purchase / Discard).
///
/// Each tab keeps its rows while Purchases is open; period, filters and
/// scroll stay while a purchase or Suppliers is pushed over it. The search
/// text is cleared on a tab switch, as on the board. Lists reload after
/// `inventoryChanged(purchases | drafts)`.
class PurchasesScreen extends ConsumerStatefulWidget {
  const PurchasesScreen({super.key, this.tab});

  /// `?tab=`: [Routes.purchasesTabPending] opens Pending from app; anything
  /// else Purchases. Read again on every route update.
  final String? tab;

  @override
  ConsumerState<PurchasesScreen> createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends ConsumerState<PurchasesScreen>
    with SingleTickerProviderStateMixin {
  late PurchasesTab _tab = PurchasesTab.parse(widget.tab);
  final _search = TextEditingController();
  final _kept = <PurchasesTab>{};
  final _leaving = <String>{};
  final _leavingPurchases = <String>{};
  final _gonePurchases = <String>{};
  bool _inFlow = false;

  /// The query of the rows on screen, per tab: the empty card follows the
  /// rows while a new query loads.
  PurchasesQuery? _shownPurchases;
  PendingQuery? _shownPending;

  late final AnimationController _bodyFade = AnimationController(
    vsync: this,
    duration: UmoMotion.tabIn,
    value: 1,
  );

  @override
  void initState() {
    super.initState();
    _keep(_tab);
    // The badge's count loads with the screen, whichever tab shows.
    ref.listenManual(pendingCountProvider, (_, _) {});
  }

  @override
  void didUpdateWidget(PurchasesScreen old) {
    super.didUpdateWidget(old);
    if (old.tab != widget.tab) _show(PurchasesTab.parse(widget.tab));
  }

  @override
  void dispose() {
    _search.dispose();
    _bodyFade.dispose();
    super.dispose();
  }

  /// The list providers drop their rows when nothing listens: a tab shown
  /// once stays loaded until Purchases closes.
  void _keep(PurchasesTab tab) {
    if (!_kept.add(tab)) return;
    switch (tab) {
      case PurchasesTab.purchases:
        ref.listenManual(purchasesListProvider, (_, _) {});
      case PurchasesTab.pending:
        ref.listenManual(pendingListProvider, (_, _) {});
    }
  }

  void _show(PurchasesTab tab) {
    if (tab == _tab) return;
    setState(() => _tab = tab);
    _keep(tab);
    _search.clear();
    ref.read(purchasesSearchProvider.notifier).clear();
    ref.read(pendingSearchProvider.notifier).clear();
    if (UmoMotion.reduced(context)) {
      _bodyFade.value = 1;
    } else {
      _bodyFade.value = 0;
      unawaited(_bodyFade.animateTo(1, curve: UmoMotion.ease));
    }
  }

  void _selectTab(PurchasesTab tab) {
    if (tab == _tab) return;
    _show(tab);
    context.go(
      tab == PurchasesTab.pending
          ? Routes.purchasesOn(Routes.purchasesTabPending)
          : Routes.purchases,
    );
  }

  Future<void> _refresh() {
    ref.invalidate(pendingCountProvider);
    return switch (_tab) {
      PurchasesTab.purchases =>
        ref.read(purchasesListProvider.notifier).refresh(),
      PurchasesTab.pending => ref.read(pendingListProvider.notifier).refresh(),
    };
  }

  Future<void> _flow(Future<void> Function() run) async {
    if (_inFlow) return;
    _inFlow = true;
    try {
      await run();
    } finally {
      _inFlow = false;
    }
  }

  /// The period sheet ("Period" / "Received between") with Canvas 4's five
  /// tiles. Closes on a business switch; a pick made for the old business
  /// is dropped.
  Future<void> _pickPeriod() async {
    final today = ref.read(businessDateProvider);
    if (today == null) return;
    final pending = _tab == PurchasesTab.pending;
    final provider = pending ? pendingPeriodProvider : purchasesPeriodProvider;
    final businessId = ref.read(activeBusinessIdProvider);
    final navigator = Navigator.of(context, rootNavigator: true);
    final current = ref.read(provider);
    var open = true;
    final switched = ref.listenManual(activeBusinessIdProvider, (prev, next) {
      if (open && prev != next) {
        open = false;
        unawaited(navigator.maybePop());
      }
    });
    final Period? picked;
    try {
      picked = await showDatePickerSheet(
        context,
        current: current,
        today: today,
        presets: PeriodPreset.purchases,
        title: pending ? context.l10n.pendingPeriodSheetTitle : null,
      );
    } finally {
      open = false;
      switched.close();
    }
    if (!mounted || picked == null || picked == current) return;
    if (ref.read(activeBusinessIdProvider) != businessId) return;
    ref.read(provider.notifier).select(picked);
    _scrollToTop();
  }

  void _showPendingAnyDay() {
    final today = ref.read(businessDateProvider);
    if (today == null) return;
    ref
        .read(pendingPeriodProvider.notifier)
        .select(Period.preset(PeriodPreset.all, today));
    _scrollToTop();
  }

  void _scrollToTop() {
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

  void _onSearch(String query) => switch (_tab) {
    PurchasesTab.purchases =>
      ref.read(purchasesSearchProvider.notifier).set(query),
    PurchasesTab.pending => ref.read(pendingSearchProvider.notifier).set(query),
  };

  void _clearSearch() {
    _search.clear();
    _onSearch('');
    FocusScope.of(context).unfocus();
  }

  Future<void> _openFilters() => _flow(() async {
    final list = ref.read(purchasesListProvider);
    final result = await showPurchasesFilterSheet(
      context,
      applied: ref.read(purchaseFiltersProvider),
      appliedCount: list.dimmed || list.page == null ? null : list.total,
    );
    if (!mounted || result == null) return;
    ref.read(purchaseFiltersProvider.notifier).apply(result);
  });

  void _openPurchase(Purchase purchase) => unawaited(
    _flow(() async {
      final result = await context.push<Object?>(
        Routes.purchase(purchase.id),
        extra: purchase,
      );
      if (result is! PurchaseRemoved || !mounted) return;
      result.claimed = true;
      unawaited(_purchaseRemoved(result));
    }),
  );

  /// A deleted purchase's row fades and closes in 250 ms; the lists reload
  /// once it has closed and the details screen is gone.
  Future<void> _purchaseRemoved(PurchaseRemoved result) async {
    final id = result.id;
    final container = ProviderScope.containerOf(context, listen: false);
    final visible =
        !_gonePurchases.contains(id) &&
        (ref.read(purchasesListProvider).page?.items.any((p) => p.id == id) ??
            false);
    if (visible) setState(() => _leavingPurchases.add(id));
    await Future.wait([
      result.gone,
      if (visible && !UmoMotion.reduced(context))
        Future<void>.delayed(UmoMotion.close),
    ]);
    if (mounted) {
      setState(() {
        _leavingPurchases.remove(id);
        _gonePurchases.add(id);
      });
    }
    purchaseDeletedIn(container);
  }

  void _openDraft(PurchaseDraft draft) => unawaited(
    _flow(() async {
      final result = await runDraftFlow(context, ref, draft);
      if (!mounted || result == null) return;
      switch (result) {
        case DraftFlowResult.complete:
          unawaited(context.push(Routes.purchaseComplete(draft.id)));
        case DraftFlowResult.discarded:
          setState(() => _leaving.add(draft.id));
      }
    }),
  );

  @override
  Widget build(BuildContext context) {
    ref.listen(activeBusinessIdProvider, (previous, next) {
      if (previous == next) return;
      if (_leaving.isEmpty &&
          _leavingPurchases.isEmpty &&
          _gonePurchases.isEmpty) {
        return;
      }
      setState(() {
        _leaving.clear();
        _leavingPurchases.clear();
        _gonePurchases.clear();
      });
    });
    final l10n = context.l10n;
    final canCreate =
        ref.watch(allowsProvider(InventoryGates.purchaseCreate)) == true;
    final canSuppliers =
        ref.watch(allowsProvider(InventoryGates.suppliers)) == true;
    final canExport =
        ref.watch(allowsProvider(InventoryGates.purchaseExport)) == true;
    final pendingCount = ref.watch(pendingCountValueProvider);
    if (_tab == PurchasesTab.purchases) {
      // The filter options load while Purchases shows, so the sheet opens
      // at its full height.
      ref.listen(suppliersProvider, (_, _) {});
      ref.listen(paymentModesProvider, (_, _) {});
    }

    final body = switch (_tab) {
      PurchasesTab.purchases => _purchasesBody(),
      PurchasesTab.pending => _pendingBody(pendingCount),
    };

    return PushedScaffold.slivers(
      title: l10n.purchasesTitle,
      backLabel: l10n.ordersBackToInventory,
      // Blocks are 14 apart on the board; the tabs', period's, search's and
      // chips' boxes reach past their drawings (see _Header).
      spacing: 10,
      onRefresh: _refresh,
      actions: [
        if (canSuppliers)
          UmoCircleButton.compact(
            icon: Symbols.local_shipping_rounded,
            label: l10n.suppliersTitle,
            onTap: () => unawaited(context.push(Routes.suppliers)),
          ),
        if (canCreate)
          UmoCircleButton.compact(
            icon: Symbols.add_rounded,
            label: l10n.titleNewPurchase,
            onTap: () => unawaited(context.push(Routes.purchaseNew)),
          ),
      ],
      slivers: [
        SliverToBoxAdapter(
          child: _Header(
            tab: _tab,
            onTab: _selectTab,
            pendingCount: pendingCount,
            onPeriod: () => unawaited(_pickPeriod()),
            onExport:
                _tab == PurchasesTab.purchases && canExport && body.hasRows
                ? (button) => unawaited(exportPurchases(button, ref))
                : null,
            searchController: _search,
            onSearch: _onSearch,
            onFilter: () => unawaited(_openFilters()),
          ),
        ),
        SliverFadeTransition(
          opacity: _bodyFade,
          sliver: SliverMainAxisGroup(
            key: ValueKey(('body', _tab)),
            slivers: body.slivers,
          ),
        ),
      ],
    );
  }

  ({List<Widget> slivers, bool hasRows}) _purchasesBody() {
    final state = ref.watch(purchasesListProvider);
    final notifier = ref.read(purchasesListProvider.notifier);
    final page = _commonStates(state, notifier.refresh);
    if (page != null) return (slivers: page, hasRows: false);
    if (!state.dimmed) _shownPurchases = state.query;
    final shown = _shownPurchases ?? state.query;
    final today = ref.watch(businessDateProvider);
    final currency = ref.watch(currencyCodeProvider);
    final businessId = ref.watch(activeBusinessIdProvider);

    final slivers = _notice(state, notifier.refresh);
    final rows = state.page!;
    final items = [
      for (final p in rows.items)
        if (!_gonePurchases.contains(p.id)) p,
    ];
    if (items.isEmpty && !(rows.items.isNotEmpty && rows.hasMore)) {
      slivers.add(
        SliverToBoxAdapter(
          child: DimWhileLoading(
            loading: state.dimmed,
            child: PurchasesFadeIn(
              key: ValueKey(('empty', shown.search, shown.filters.isEmpty)),
              child: PurchasesEmptyCard(
                search: shown.search,
                filtered: !shown.filters.isEmpty,
                onClearSearch: _clearSearch,
                onClearFilters: () =>
                    ref.read(purchaseFiltersProvider.notifier).clear(),
              ),
            ),
          ),
        ),
      );
      return (slivers: slivers, hasRows: false);
    }
    slivers.add(
      PagedCardSliver<Purchase>(
        key: ValueKey(('purchases', businessId)),
        page: items.length == rows.items.length
            ? rows
            : PagedItems(
                items: items,
                nextPage: rows.nextPage,
                hasMore: rows.hasMore,
                total: rows.total,
                loadingMore: rows.loadingMore,
                loadMoreError: rows.loadMoreError,
              ),
        dimmed: state.dimmed,
        onLoadMore: () => unawaited(notifier.loadMore()),
        onRetry: () => unawaited(notifier.retryMore()),
        itemBuilder: (context, purchase, _) => PurchaseRow(
          key: ValueKey(purchase.id),
          purchase: purchase,
          today: today,
          currency: currency,
          leaving: _leavingPurchases.contains(purchase.id),
          onTap: purchase.id.isEmpty ? null : () => _openPurchase(purchase),
        ),
      ),
    );
    return (slivers: slivers, hasRows: !state.dimmed);
  }

  ({List<Widget> slivers, bool hasRows}) _pendingBody(int? pendingCount) {
    final state = ref.watch(pendingListProvider);
    final notifier = ref.read(pendingListProvider.notifier);
    final page = _commonStates(state, notifier.refresh);
    if (page != null) return (slivers: page, hasRows: false);
    if (!state.dimmed) _shownPending = state.query;
    final shown = _shownPending ?? state.query;
    final today = ref.watch(businessDateProvider);
    final currency = ref.watch(currencyCodeProvider);
    final businessId = ref.watch(activeBusinessIdProvider);

    final slivers = _notice(state, notifier.refresh);
    final items = state.page!.items;
    final remaining = items.where((d) => !_leaving.contains(d.id));
    if (items.isEmpty || (remaining.isEmpty && !state.loading)) {
      final period = shown.period;
      slivers.add(
        SliverToBoxAdapter(
          child: DimWhileLoading(
            loading: state.dimmed,
            child: PurchasesFadeIn(
              key: ValueKey(('pending-empty', shown.search, pendingCount)),
              child: PendingEmptyCard(
                search: shown.search,
                noneAtAll: pendingCount == 0,
                onClearSearch: _clearSearch,
                onShowAnyDay: period == null || period.isOpenEnded
                    ? null
                    : _showPendingAnyDay,
              ),
            ),
          ),
        ),
      );
      return (slivers: slivers, hasRows: false);
    }
    slivers.add(
      PagedCardSliver<PurchaseDraft>(
        key: ValueKey(('pending', businessId)),
        page: state.page!,
        dimmed: state.dimmed,
        onLoadMore: () => unawaited(notifier.loadMore()),
        onRetry: () => unawaited(notifier.retryMore()),
        itemBuilder: (context, draft, _) => PendingRow(
          key: ValueKey(draft.id),
          draft: draft,
          today: today,
          currency: currency,
          leaving: _leaving.contains(draft.id),
          onTap: draft.id.isEmpty ? null : () => _openDraft(draft),
        ),
      ),
    );
    return (slivers: slivers, hasRows: !state.dimmed);
  }

  /// The skeleton or the error card when there are no rows to show; null
  /// once a page is in.
  List<Widget>? _commonStates<T, Q>(
    PagedState<T, Q> state,
    Future<void> Function() retry,
  ) {
    if (!state.allowed) return const [];
    if (state.showSkeleton) {
      return [
        SliverToBoxAdapter(
          child: ListSkeleton(label: context.l10n.purchasesLoadingA11y),
        ),
      ];
    }
    if (state.showError) {
      return [
        SliverToBoxAdapter(
          child: PurchasesFadeIn(
            key: ValueKey(('error', state.offline)),
            child: PurchasesErrorCard(
              error: state.error!,
              onRetry: () => unawaited(retry()),
            ),
          ),
        ),
      ];
    }
    return null;
  }

  List<Widget> _notice<T, Q>(
    PagedState<T, Q> state,
    Future<void> Function() retry,
  ) => [
    if (state.refreshError != null)
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: PurchasesFadeIn(
            child: PurchasesRefreshNotice(
              offline: state.offline,
              onRetry: () => unawaited(retry()),
            ),
          ),
        ),
      ),
  ];
}

/// "Received This week · 22/11 – 28/11", "Received · Any day" for All.
String _pendingLabel(Period period, UmoDateFormat f) => period.isOpenEnded
    ? f.l10n.pendingPeriodAll
    : f.l10n.pendingPeriodLabel(period.label(f));

/// The block above the list, scrolling with it (Canvas 4 Purchases): the
/// tabs, the period row (Export at the right on Purchases), the search
/// (with the filter button on Purchases) and the applied chips.
///
/// The board puts blocks 14 apart, the period row with −6 margins. The
/// tabs, period button and search are 48 pt boxes around 44 pt drawings
/// (2 pt slop each side), the chips 48 around 40 (4 pt), so the gaps here
/// are shorter by those slops; the scaffold adds 10 above and below.
class _Header extends ConsumerWidget {
  const _Header({
    required this.tab,
    required this.onTab,
    required this.pendingCount,
    required this.onPeriod,
    required this.onExport,
    required this.searchController,
    required this.onSearch,
    required this.onFilter,
  });

  final PurchasesTab tab;
  final ValueChanged<PurchasesTab> onTab;
  final int? pendingCount;
  final VoidCallback onPeriod;
  final ValueChanged<BuildContext>? onExport;
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final purchases = tab == PurchasesTab.purchases;
    final filters = purchases
        ? ref.watch(purchaseFiltersProvider)
        : PurchaseFilters.none;
    final chips = filters.chips;
    final count = pendingCount;
    final today = ref.watch(businessDateProvider);
    final f = UmoDateFormat.of(context, currentYear: today?.year);

    final Widget periodButton;
    if (purchases) {
      periodButton = PeriodButton(
        period: ref.watch(purchasesPeriodProvider),
        onTap: onPeriod,
        placement: PeriodButtonPlacement.leading,
      );
    } else {
      final period = ref.watch(pendingPeriodProvider);
      periodButton = period == null
          ? PeriodButton(
              period: null,
              onTap: onPeriod,
              placement: PeriodButtonPlacement.leading,
            )
          : PeriodButton.label(
              label: _pendingLabel(period, f),
              semanticLabel: l10n.pendingPeriodA11y(
                period.name(f) ?? period.span(f),
              ),
              onTap: onPeriod,
              placement: PeriodButtonPlacement.leading,
            );
    }

    final rtl = Directionality.of(context) == TextDirection.rtl;
    final exportTap = onExport;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 12 pt from the title's 41 pt line to the tabs' 48 pt box (14 to
        // their drawing).
        const SizedBox(height: 2),
        UmoTextTabs<PurchasesTab>(
          tabs: [
            (PurchasesTab.purchases, l10n.purchasesTabPurchases),
            (PurchasesTab.pending, l10n.purchasesTabPending),
          ],
          selected: tab,
          onChanged: onTab,
          semanticLabel: l10n.purchasesTitle,
          badges: count == null
              ? null
              : {
                  PurchasesTab.pending: (
                    count: count,
                    label: l10n.purchasesPendingCountA11y(count),
                  ),
                },
        ),
        // Tabs to the period drawing: 14 − 6; less both boxes' slop.
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: periodButton,
              ),
            ),
            AnimatedSwitcher(
              duration: UmoMotion.reduced(context)
                  ? Duration.zero
                  : UmoMotion.select,
              child: exportTap == null
                  ? const SizedBox(key: ValueKey('none'), height: 48)
                  : _ExportButton(
                      key: const ValueKey('export'),
                      label: l10n.purchasesExportTitle,
                      onTap: exportTap,
                    ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          spacing: purchases ? 4 : 0,
          children: [
            Expanded(
              child: UmoSearchField(
                controller: searchController,
                placeholder: purchases
                    ? l10n.purchasesSearch
                    : l10n.pendingSearch,
                clearLabel: l10n.clearSearch,
                onQuery: onSearch,
              ),
            ),
            if (purchases)
              Transform.translate(
                offset: Offset(rtl ? -2 : 2, 0),
                child: FilterButton(
                  count: filters.count,
                  onTap: onFilter,
                  semanticLabel: filters.count > 0
                      ? l10n.filterButtonCountA11y(filters.count)
                      : l10n.filterButtonA11y,
                ),
              ),
          ],
        ),
        AppliedFilterChips(
          padding: const EdgeInsets.only(top: 8),
          clearAllLabel: l10n.clearAll,
          onClearAll: () => ref.read(purchaseFiltersProvider.notifier).clear(),
          filters: [
            for (final chip in chips)
              AppliedFilter(
                label: chip.label,
                semanticLabel: l10n.removeFilterA11y(chip.label),
                onRemove: () => ref
                    .read(purchaseFiltersProvider.notifier)
                    .remove(chip.field),
              ),
          ],
        ),
        // 14 pt to the card under the search drawing, 14 under the chips'.
        AnimatedContainer(
          duration: UmoMotion.reduced(context)
              ? Duration.zero
              : UmoMotion.expand,
          curve: UmoMotion.ease,
          height: chips.isEmpty ? 2 : 0,
        ),
      ],
    );
  }
}

/// `ios_share` 24 #2563EB at the end of a 48 pt target; pressed 0.95.
class _ExportButton extends StatelessWidget {
  const _ExportButton({super.key, required this.label, required this.onTap});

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
