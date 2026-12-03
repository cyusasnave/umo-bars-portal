import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/core/widgets/whole_words_text.dart';
import 'package:umo_bars_portal/features/staff/plans/application/plans_controller.dart';
import 'package:umo_bars_portal/features/staff/plans/presentation/plan_actions.dart';
import 'package:umo_bars_portal/features/staff/plans/presentation/plan_row.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart';

/// The Plans tab root (Routes.staffPlans, Canvas 8 Plans): the search
/// field, then one card of plans, 20 a page, with the count under it once
/// the last page is in. Searches name and plan type 300 ms after typing
/// stops. A row pushes the plan's details; "+" (CREATE) opens New plan.
/// A plan deleted from its details collapses out of the card with the
/// toast above the tab bar.
class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});

  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  final _search = TextEditingController();

  // Deleted rows fade out ([_leaving]) and stay hidden ([_gone]) until the
  // page 1 that no longer has them lands.
  final _leaving = <String>{};
  final _gone = <String>{};
  int _overlay = 0;
  ({List<StaffPlan> source, int overlay, List<StaffPlan> rows})? _cache;

  /// The query the rows on screen were asked with.
  String _shownQuery = '';
  bool _inFlow = false;
  ProviderContainer? _container;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _container = ProviderScope.containerOf(context, listen: false);
  }

  @override
  void dispose() {
    // A row closed before its fade ended still owes the reload.
    final container = _container;
    if (_leaving.isNotEmpty && container != null) {
      unawaited(
        Future.microtask(
          () => container.read(staffPlansRevisionProvider.notifier).bump(),
        ),
      );
    }
    _search.dispose();
    super.dispose();
  }

  void _newPlan() => unawaited(openPlanForm(context));

  void _openPlan(StaffPlan plan) {
    if (_inFlow) return;
    _inFlow = true;
    final pushed = context.push<Object?>(
      Routes.staffPlan(plan.id),
      extra: plan,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _inFlow = false);
    unawaited(
      pushed.then((result) {
        if (result is PlanRemoved && mounted) unawaited(_removed(result));
      }),
    );
  }

  /// The details popped after a delete (or a 404): the row leaves once the
  /// passcode sheet is down, with the toast.
  Future<void> _removed(PlanRemoved removed) async {
    await umoSheetsClosed();
    if (!mounted) {
      _container?.read(staffPlansRevisionProvider.notifier).bump();
      return;
    }
    final l10n = context.l10n;
    showUmoToast(
      context,
      removed.deleted ? l10n.staffPlanDeletedToast : l10n.staffPlanGone,
    );
    final id = removed.plan.id;
    if (_rowsOnScreen().any((p) => p.id == id)) {
      setState(() {
        _leaving.add(id);
        _overlay++;
      });
    } else {
      _left(id);
    }
  }

  void _left(String id) {
    if (!mounted) {
      _container?.read(staffPlansRevisionProvider.notifier).bump();
      return;
    }
    setState(() {
      _leaving.remove(id);
      _gone.add(id);
      _overlay++;
    });
    ref.staffPlansChanged();
  }

  void _clearSearch() {
    _search.clear();
    FocusScope.of(context).unfocus();
  }

  List<StaffPlan> _rowsOnScreen() {
    final page = ref.read(staffPlansListProvider).page;
    return page == null ? const [] : _rows(page.items);
  }

  /// The page's rows without the deleted ones; the same list until either
  /// changes, so the card asks for the next page once per change.
  List<StaffPlan> _rows(List<StaffPlan> source) {
    final cache = _cache;
    if (cache != null &&
        identical(cache.source, source) &&
        cache.overlay == _overlay) {
      return cache.rows;
    }
    final rows = List<StaffPlan>.unmodifiable([
      for (final p in source)
        if (!_gone.contains(p.id)) p,
    ]);
    _cache = (source: source, overlay: _overlay, rows: rows);
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(staffPlansListProvider, (previous, next) {
      final landed =
          previous != null &&
          previous.loading &&
          !next.loading &&
          next.error == null;
      if (landed && _gone.isNotEmpty && _leaving.isEmpty) {
        // Page 1 no longer has them.
        setState(() {
          _gone.clear();
          _overlay++;
        });
      }
    });

    final l10n = context.l10n;
    final state = ref.watch(staffPlansListProvider);
    final notifier = ref.read(staffPlansListProvider.notifier);
    final canCreate = ref.watch(allowsProvider(StaffGates.planCreate)) == true;

    return TabRootScaffold.slivers(
      title: l10n.tabPlans,
      // Board: the column starts 70 pt under the status bar; the search
      // box has 2 pt of slop above and below it.
      contentTop: 70 - UmoSearchField.hitSlop,
      onRefresh: notifier.refresh,
      trailing: [
        if (canCreate)
          UmoCircleButton(
            icon: Symbols.add_rounded,
            label: l10n.staffPlansNew,
            onTap: _newPlan,
          ),
      ],
      header: [
        SliverToBoxAdapter(
          child: UmoSearchField(
            placeholder: l10n.staffPlansSearch,
            controller: _search,
            onQuery: notifier.search,
          ),
        ),
        const SliverToBoxAdapter(
          child: SizedBox(height: 14 - UmoSearchField.hitSlop),
        ),
      ],
      body: _body(state, canCreate: canCreate),
    );
  }

  List<Widget> _body(
    PagedState<StaffPlan, String> state, {
    required bool canCreate,
  }) {
    if (!state.allowed) return const [SliverToBoxAdapter(child: SizedBox())];
    final l10n = context.l10n;
    final notifier = ref.read(staffPlansListProvider.notifier);
    void retry() => unawaited(notifier.refresh());

    if (state.showSkeleton) {
      return [
        SliverToBoxAdapter(
          child: ListSkeleton(label: l10n.staffPlansLoadingA11y),
        ),
      ];
    }
    if (state.showError) {
      final offline = state.offline;
      return [
        SliverToBoxAdapter(
          child: _FadeIn(
            key: ValueKey(('error', offline)),
            child: StateCard(
              variant: StateCardVariant.list,
              liveRegion: true,
              icon: offline
                  ? Symbols.wifi_off_rounded
                  : Symbols.cloud_off_rounded,
              iconColor: offline ? UmoColors.textSecondary : UmoColors.danger,
              title: offline
                  ? l10n.noConnectionTitle
                  : l10n.staffPlansErrorTitle,
              body: offline ? l10n.noConnectionBody : l10n.staffPlansErrorBody,
              actionLabel: l10n.tryAgain,
              actionIcon: Symbols.refresh_rounded,
              onAction: retry,
            ),
          ),
        ),
      ];
    }

    final page = state.page!;
    if (!state.dimmed) _shownQuery = state.query;
    final rows = _rows(page.items);

    final slivers = <Widget>[
      if (state.refreshError != null)
        SliverPadding(
          padding: const EdgeInsets.only(bottom: 14),
          sliver: SliverToBoxAdapter(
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

    if (rows.isEmpty) {
      final query = _shownQuery;
      slivers.add(
        SliverToBoxAdapter(
          child: DimWhileLoading(
            loading: state.dimmed,
            child: query.isEmpty
                ? _FadeIn(
                    key: const ValueKey('empty'),
                    child: StateCard(
                      variant: StateCardVariant.list,
                      liveRegion: true,
                      icon: Symbols.workspace_premium_rounded,
                      title: l10n.staffPlansEmptyTitle,
                      actionKind: StateCardAction.primary,
                      actionIcon: Symbols.add_rounded,
                      actionLabel: canCreate ? l10n.staffPlansNew : null,
                      onAction: canCreate ? _newPlan : null,
                    ),
                  )
                : _FadeIn(
                    key: ValueKey(('no-match', query)),
                    child: _NoResultsCard(
                      title: l10n.listNoResults(query),
                      onClear: _clearSearch,
                    ),
                  ),
          ),
        ),
      );
      return slivers;
    }

    final total = page.total;
    final shownTotal = total == null
        ? rows.length
        : total - (page.items.length - rows.length);
    slivers.add(
      PagedCardSliver<StaffPlan>(
        page: PagedItems(
          items: rows,
          nextPage: page.nextPage,
          hasMore: page.hasMore,
          total: total,
          loadingMore: page.loadingMore,
          loadMoreError: page.loadMoreError,
        ),
        dimmed: state.dimmed,
        onLoadMore: () => unawaited(notifier.loadMore()),
        onRetry: () => unawaited(notifier.retryMore()),
        itemBuilder: (context, plan, _) => PlanRow(
          key: ValueKey(plan.id),
          plan: plan,
          onTap: () => _openPlan(plan),
          leaving: _leaving.contains(plan.id),
          onLeft: () => _left(plan.id),
        ),
      ),
    );
    if (!page.hasMore) {
      slivers.add(
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
          sliver: SliverToBoxAdapter(
            child: Semantics(
              liveRegion: _shownQuery.isNotEmpty,
              child: Text(
                l10n.staffPlansCount(shownTotal < 0 ? 0 : shownTotal),
                textAlign: TextAlign.center,
                style: UmoType.footnote.copyWith(color: UmoColors.textTertiary),
              ),
            ),
          ),
        ),
      );
    }
    return slivers;
  }
}

/// "No results for “Platinum”" (Canvas 8 PlanNoResults): the card padding
/// 32 24, search_off 44 #A1A1AA, the 20/25 title, then the ".tlink" Clear
/// search, 10 pt apart. The title is announced.
class _NoResultsCard extends StatelessWidget {
  const _NoResultsCard({required this.title, required this.onClear});

  final String title;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return UmoCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            const ExcludeSemantics(
              child: Icon(
                Symbols.search_off_rounded,
                size: 44,
                color: UmoColors.chevron,
              ),
            ),
            Semantics(
              liveRegion: true,
              header: true,
              child: WholeWordsText(
                title,
                style: UmoType.cardTitle,
                textAlign: TextAlign.center,
              ),
            ),
            UmoTextButton(
              label: context.l10n.clearSearch,
              onPressed: onClear,
              fontSize: 15,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
          ],
        ),
      ),
    );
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
