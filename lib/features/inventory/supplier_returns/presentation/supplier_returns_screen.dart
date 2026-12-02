import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_picker_sheet.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/application/return_window.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/application/returns_list.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/data/return_models.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/presentation/return_details_sheet.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/presentation/return_rows.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/presentation/return_window_sheet.dart';

/// Supplier returns (`Routes.supplierReturns`), pushed in the Inventory
/// branch with the tab bar kept: the period (Purchases' presets, This week
/// by default), the notes search, the rows (details sheet, passcode
/// delete), the Return window button (READ shows the value) and "+" (New
/// return, CREATE).
class SupplierReturnsScreen extends ConsumerStatefulWidget {
  const SupplierReturnsScreen({super.key});

  @override
  ConsumerState<SupplierReturnsScreen> createState() =>
      _SupplierReturnsScreenState();
}

class _SupplierReturnsScreenState extends ConsumerState<SupplierReturnsScreen> {
  final _search = TextEditingController();

  /// Rows fading out after a delete, then hidden until the list reloads.
  final _leaving = <String>{};
  final _removed = <String>{};

  /// The query of the rows on screen, so the empty card follows them.
  ReturnsQuery? _shown;
  bool _inFlow = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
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

  void _newReturn() => unawaited(context.push(Routes.supplierReturnNewFor()));

  void _openWindow() => unawaited(
    _flow(() async {
      final saved = await showReturnWindowSheet(context);
      if (saved == null || !mounted) return;
      showUmoToast(context, context.l10n.returnWindowSaved(saved));
    }),
  );

  void _openReturn(StockReturn ret) => unawaited(
    _flow(() async {
      final deleted = await runReturnFlow(context, ref, ret);
      if (!deleted || !mounted) return;
      await umoSheetsClosed();
      if (!mounted) return;
      setState(() => _leaving.add(ret.id));
      showUmoToast(context, context.l10n.returnDeletedToast);
    }),
  );

  void _left(String id) {
    if (!mounted) return;
    setState(() {
      _leaving.remove(id);
      _removed.add(id);
    });
    unawaited(ref.read(supplierReturnsProvider.notifier).refresh());
  }

  /// Closes on a business switch; a pick made from the old business's T is
  /// dropped. Every new period reloads page 1 (rows dimmed) from the top.
  Future<void> _pickPeriod() async {
    final today = ref.read(businessDateProvider);
    if (today == null) return;
    final businessId = ref.read(activeBusinessIdProvider);
    final current = ref.read(returnsPeriodProvider);
    final picked = await _closingOnSwitch(
      () => showDatePickerSheet(
        context,
        current: current,
        today: today,
        presets: PeriodPreset.purchases,
        title: context.l10n.movFilterByDate,
      ),
    );
    if (!mounted || picked == null || picked == current) return;
    if (ref.read(activeBusinessIdProvider) != businessId) return;
    ref.read(returnsPeriodProvider.notifier).select(picked);
    _scrollToTop();
  }

  Future<Period?> _closingOnSwitch(Future<Period?> Function() open) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    var up = true;
    final switched = ref.listenManual(activeBusinessIdProvider, (prev, next) {
      if (up && prev != next) {
        up = false;
        unawaited(navigator.maybePop());
      }
    });
    try {
      return await open();
    } finally {
      up = false;
      switched.close();
    }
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

  @override
  Widget build(BuildContext context) {
    ref.listen(activeBusinessIdProvider, (previous, next) {
      if (previous != next && (_leaving.isNotEmpty || _removed.isNotEmpty)) {
        setState(() {
          _leaving.clear();
          _removed.clear();
        });
      }
    });
    final l10n = context.l10n;
    final state = ref.watch(supplierReturnsProvider);
    final notifier = ref.read(supplierReturnsProvider.notifier);
    final period = ref.watch(returnsPeriodProvider);
    final days = ref.watch(returnWindowProvider).value;
    final canCreate =
        ref.watch(allowsProvider(InventoryGates.supplierReturnCreate)) == true;
    final windowLabel = days == null
        ? l10n.returnWindowTitle
        : l10n.returnsWindowButton(days);

    return PushedScaffold.slivers(
      title: l10n.returnsTitle,
      backLabel: l10n.ordersBackToInventory,
      // The period button's 48 pt box starts 2 pt above its drawing, 10 pt
      // under the title.
      spacing: 8,
      onRefresh: notifier.refresh,
      actions: [
        UmoCircleButton.compact(
          icon: Symbols.event_repeat_rounded,
          label: windowLabel,
          onTap: _openWindow,
        ),
        if (canCreate)
          UmoCircleButton.compact(
            icon: Symbols.add_rounded,
            label: l10n.returnsNew,
            onTap: _newReturn,
          ),
      ],
      slivers: [
        SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: PeriodButton(
                      period: period,
                      onTap: () => unawaited(_pickPeriod()),
                      placement: PeriodButtonPlacement.leading,
                    ),
                  ),
                  // 8 pt between the drawings (2 pt slop on each box).
                  const SizedBox(height: 8 - 2 - UmoSearchField.hitSlop),
                  UmoSearchField(
                    controller: _search,
                    placeholder: l10n.returnsSearch,
                    clearLabel: l10n.clearSearch,
                    onQuery: ref.read(returnsSearchProvider.notifier).set,
                  ),
                  const SizedBox(height: 14 - UmoSearchField.hitSlop),
                ],
              ),
            ),
            ..._body(state),
          ],
        ),
      ],
    );
  }

  List<Widget> _body(PagedState<StockReturn, ReturnsQuery> state) {
    if (!state.allowed) return const [];
    final l10n = context.l10n;
    final notifier = ref.read(supplierReturnsProvider.notifier);
    Future<void> retry() => notifier.refresh();

    if (state.showSkeleton) {
      return [
        SliverToBoxAdapter(
          child: ListSkeleton(label: l10n.returnsLoadingA11y, rows: 6),
        ),
      ];
    }
    if (state.showError) {
      return [
        SliverToBoxAdapter(
          child: _FadeIn(
            key: ValueKey(('error', state.offline)),
            child: ErrorStateView(
              error: state.error!,
              onRetry: () => unawaited(retry()),
              offlineBody: l10n.returnsOfflineBody,
              errorTitle: l10n.returnsErrorTitle,
            ),
          ),
        ),
      ];
    }

    final page = state.page!;
    if (!state.dimmed) _shown = state.query;
    final shown = _shown ?? state.query;
    final currency = ref.watch(currencyCodeProvider);
    final year = ref.watch(businessDateProvider)?.year ?? DateTime.now().year;
    final businessId = ref.watch(activeBusinessIdProvider);
    final rows = [
      for (final ret in page.items)
        if (!_removed.contains(ret.id)) ret,
    ];

    final notice = state.refreshError;
    final slivers = <Widget>[
      if (notice != null)
        SliverPadding(
          padding: const EdgeInsets.only(bottom: 12),
          sliver: SliverToBoxAdapter(
            child: _FadeIn(
              child: InlineNotice(
                lead: isOfflineError(notice)
                    ? l10n.listRefreshOfflineLead
                    : l10n.listRefreshFailedLead,
                body: l10n.listRefreshStaleBody,
                actionLabel: l10n.tryAgain,
                onAction: () => unawaited(retry()),
              ),
            ),
          ),
        ),
    ];

    if (rows.isEmpty) {
      final searching = shown.search.isNotEmpty;
      slivers.add(
        SliverToBoxAdapter(
          child: DimWhileLoading(
            loading: state.dimmed,
            child: _FadeIn(
              key: ValueKey(('empty', shown.search)),
              child: searching
                  ? StateCard(
                      variant: StateCardVariant.list,
                      liveRegion: true,
                      icon: Symbols.search_off_rounded,
                      title: l10n.listNoResults(shown.search),
                      body: l10n.returnsSearchHint,
                      actionLabel: l10n.clearSearch,
                      onAction: _search.clear,
                    )
                  : StateCard(
                      variant: StateCardVariant.list,
                      icon: Symbols.assignment_return_rounded,
                      title: l10n.returnsEmptyTitle,
                      body: l10n.returnsEmptyBody,
                    ),
            ),
          ),
        ),
      );
      return slivers;
    }

    slivers.add(
      PagedCardSliver<StockReturn>(
        key: ValueKey(('rows', businessId)),
        page: PagedItems(
          items: rows,
          nextPage: page.nextPage,
          hasMore: page.hasMore,
          total: page.total,
          loadingMore: page.loadingMore,
          loadMoreError: page.loadMoreError,
        ),
        dimmed: state.dimmed,
        onLoadMore: () => unawaited(notifier.loadMore()),
        onRetry: () => unawaited(notifier.retryMore()),
        itemBuilder: (context, ret, _) => ReturnRow(
          key: ValueKey(ret.id),
          ret: ret,
          currency: currency,
          currentYear: year,
          onTap: () => _openReturn(ret),
          leaving: _leaving.contains(ret.id),
          onLeft: () => _left(ret.id),
        ),
      ),
    );
    return slivers;
  }
}

/// State cards fade in over 150 ms when they appear; at once under Reduce
/// Motion.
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
