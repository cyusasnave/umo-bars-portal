import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_picker_sheet.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/inventory/movements/application/movement_forms.dart';
import 'package:umo_bars_portal/features/inventory/movements/application/movement_lists.dart';
import 'package:umo_bars_portal/features/inventory/movements/data/movement_models.dart';
import 'package:umo_bars_portal/features/inventory/movements/presentation/delete_movement.dart';
import 'package:umo_bars_portal/features/inventory/movements/presentation/movement_rows.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/movement_kind.dart';

/// One movement list (Canvas 4 Movements, MovDamages, MovLosses, MovGifts),
/// pushed from its hub row; the tab bar stays with Inventory selected. No
/// kind switcher (critic 42).
///
/// "Filter by date" (Today, Yesterday, This week, This month or a custom
/// range; This week first, kept for the session), "Search product or
/// reason", "+" (CREATE) pushing the kind's form, then the rows 20 a page
/// with M3's skeleton, empty, no-results, offline, error and refresh
/// states. A row opens its details sheet; Delete there asks the passcode
/// and the row leaves.
class MovementListScreen extends ConsumerStatefulWidget {
  const MovementListScreen({super.key, required this.kind});

  /// Which list.
  final MovementRoute kind;

  @override
  ConsumerState<MovementListScreen> createState() => _MovementListScreenState();
}

class _MovementListScreenState extends ConsumerState<MovementListScreen> {
  late final MovementKind _kind = MovementKind.of(widget.kind);
  final _search = TextEditingController();

  /// Rows fading out after a delete, then rows already gone from the
  /// server whose page 1 hasn't reloaded yet.
  final _leaving = <String>{};
  final _removed = <String>{};
  bool _inFlow = false;

  /// The query of the rows on screen: while a new one loads, the dimmed
  /// rows' empty card follows them.
  MovementQuery? _shown;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String query) => ref
      .read(movementListProvider(_kind).notifier)
      .updateQuery((q) => q.copyWith(search: query.trim()));

  Future<void> _pickPeriod() async {
    final today = ref.read(businessDateProvider);
    if (today == null) return;
    final businessId = ref.read(activeBusinessIdProvider);
    final periods = movementPeriodProvider(_kind);
    final current = ref.read(periods);
    final picked = await showWhileSameBusiness(
      context,
      () => showDatePickerSheet(
        context,
        current: current,
        today: today,
        presets: PeriodPreset.movements,
        title: context.l10n.movFilterByDate,
      ),
    );
    if (!mounted || picked == null || picked == current) return;
    if (ref.read(activeBusinessIdProvider) != businessId) return;
    ref.read(periods.notifier).select(picked);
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

  void _newEntry() => unawaited(context.push(Routes.movementNew(widget.kind)));

  void _open(StockMovement movement) {
    if (_inFlow) return;
    _inFlow = true;
    unawaited(() async {
      try {
        final removed = await runMovementFlow(
          context,
          ref,
          kind: _kind,
          movement: movement,
        );
        if (removed == null || !mounted) return;
        await umoSheetsClosed();
        if (!mounted) return;
        setState(() => _leaving.add(removed.movement.id));
        if (removed.deleted) {
          showUmoToast(context, _kind.deletedToast(context.l10n));
        }
        ref.movementsChanged(_kind);
      } finally {
        _inFlow = false;
      }
    }());
  }

  void _left(String id) {
    if (!mounted) return;
    setState(() {
      _leaving.remove(id);
      _removed.add(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(activeBusinessIdProvider, (previous, next) {
      if (previous != next) {
        setState(() {
          _leaving.clear();
          _removed.clear();
          _shown = null;
        });
      }
    });
    final l10n = context.l10n;
    final provider = movementListProvider(_kind);
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final period = ref.watch(movementPeriodProvider(_kind));
    final canCreate = ref.watch(allowsProvider(_kind.gates.create)) == true;

    return PushedScaffold.slivers(
      title: _kind.listTitle(l10n),
      backLabel: l10n.ordersBackToInventory,
      spacing: 0,
      onRefresh: notifier.refresh,
      actions: [
        if (canCreate)
          UmoCircleButton.compact(
            icon: Symbols.add_rounded,
            label: _kind.formTitle(l10n),
            onTap: _newEntry,
          ),
      ],
      slivers: [
        SliverToBoxAdapter(
          // Board: the period row 10 pt under the title, the search 8 pt
          // under it, the card 14 pt lower; the period button and the
          // search are 48 pt boxes around 44 pt drawings.
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: PeriodButton(
                  period: period,
                  placement: PeriodButtonPlacement.leading,
                  onTap: () => unawaited(_pickPeriod()),
                ),
              ),
              const SizedBox(height: 4),
              UmoSearchField(
                placeholder: l10n.movSearch,
                controller: _search,
                onQuery: _onSearch,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
        SliverMainAxisGroup(slivers: _body(state, canCreate: canCreate)),
      ],
    );
  }

  List<Widget> _body(
    PagedState<StockMovement, MovementQuery> state, {
    required bool canCreate,
  }) {
    if (!state.allowed) return const [];
    final l10n = context.l10n;
    final notifier = ref.read(movementListProvider(_kind).notifier);
    Future<void> retry() => notifier.refresh();

    if (state.showSkeleton) {
      return [
        SliverToBoxAdapter(
          child: ListSkeleton(label: l10n.movLoadingA11y, rows: 6),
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
              offlineBody: l10n.movOfflineBody,
              errorTitle: l10n.movErrorTitle,
            ),
          ),
        ),
      ];
    }

    var page = state.page!;
    if (!state.dimmed) _shown = state.query;
    final shown = _shown ?? state.query;
    if (_removed.isNotEmpty) {
      page = PagedItems(
        items: [
          for (final m in page.items)
            if (!_removed.contains(m.id)) m,
        ],
        nextPage: page.nextPage,
        hasMore: page.hasMore,
        total: page.total,
        loadingMore: page.loadingMore,
        loadMoreError: page.loadMoreError,
      );
    }
    final today = ref.watch(businessDateProvider);
    final currency = ref.watch(currencyCodeProvider);
    final businessId = ref.watch(activeBusinessIdProvider);
    final dates = UmoDateFormat(
      l10n,
      currentYear: today?.year ?? DateTime.now().year,
    );

    final slivers = <Widget>[
      if (state.refreshError != null)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _FadeIn(
              child: InlineNotice(
                lead: state.offline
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

    if (page.items.isEmpty && !page.hasMore) {
      slivers.add(
        SliverToBoxAdapter(
          child: DimWhileLoading(
            loading: state.dimmed,
            child: _emptyCard(shown, canCreate: canCreate),
          ),
        ),
      );
      return slivers;
    }

    slivers.add(
      PagedCardSliver<StockMovement>(
        key: ValueKey(('rows', businessId)),
        page: page,
        dimmed: state.dimmed,
        onLoadMore: () => unawaited(notifier.loadMore()),
        onRetry: () => unawaited(notifier.retryMore()),
        itemBuilder: (context, movement, _) => MovementRow(
          key: ValueKey(movement.id),
          kind: _kind,
          movement: movement,
          dates: dates,
          currency: currency,
          onTap: () => _open(movement),
          leaving: _leaving.contains(movement.id),
          onLeft: () => _left(movement.id),
        ),
      ),
    );
    return slivers;
  }

  /// A search wins over the period: "No results for “…”" with what the
  /// search covers and Clear search; else "No damages today | yesterday |
  /// in this period".
  Widget _emptyCard(MovementQuery shown, {required bool canCreate}) {
    final l10n = context.l10n;
    if (shown.search.isNotEmpty) {
      return _FadeIn(
        key: ValueKey(('search', shown.search)),
        child: StateCard(
          variant: StateCardVariant.list,
          liveRegion: true,
          icon: Symbols.search_off_rounded,
          title: l10n.listNoResults(shown.search),
          body: l10n.movSearchHint,
          actionLabel: l10n.clearSearch,
          onAction: _search.clear,
        ),
      );
    }
    final periodKey = switch (shown.period?.preset) {
      PeriodPreset.today => 'today',
      PeriodPreset.yesterday => 'yesterday',
      _ => 'other',
    };
    return _FadeIn(
      key: ValueKey(('empty', periodKey)),
      child: StateCard(
        variant: StateCardVariant.list,
        liveRegion: true,
        icon: _kind.icon,
        title: _kind.emptyTitle(l10n, periodKey),
        body: canCreate ? l10n.movEmptyBodyCanAdd : l10n.movEmptyBody,
      ),
    );
  }
}

/// State cards fade in over 150 ms; at once under Reduce Motion.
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
