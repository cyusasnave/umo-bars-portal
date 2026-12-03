import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/staff/apps/application/apps_providers.dart';
import 'package:umo_bars_portal/features/staff/apps/presentation/app_row.dart';
import 'package:umo_bars_portal/features/staff/apps/presentation/application_form_sheet.dart';
import 'package:umo_bars_portal/features/staff/apps/presentation/application_sheet.dart';

/// The Apps tab root, titled Applications (Routes.staffApps, Canvas 8): the
/// search (name, 300 ms), every application in one card (20 a page), the
/// count under it. A row opens the application sheet; + (CREATE) New
/// application.
class ApplicationsScreen extends ConsumerStatefulWidget {
  const ApplicationsScreen({super.key});

  @override
  ConsumerState<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends ConsumerState<ApplicationsScreen> {
  final _search = TextEditingController();

  // Saves show at once, before page 1 comes back; both clear when a page 1
  // lands. Deleted rows fade out ([_leaving]) and stay hidden.
  final _added = <StaffApplication>[];
  final _edited = <String, StaffApplication>{};
  final _leaving = <String>{};
  final _gone = <String>{};
  int _overlay = 0;
  String _shownQuery = '';
  bool _inFlow = false;

  ({List<StaffApplication> source, int overlay, List<StaffApplication> rows})?
  _cache;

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

  void _changeOverlay(VoidCallback change) {
    if (!mounted) return;
    setState(() {
      change();
      _overlay++;
    });
  }

  void _newApp() => unawaited(
    _flow(() async {
      final saved = await showApplicationFormSheet(context);
      if (saved == null || saved.id.isEmpty || _shownQuery.isNotEmpty) return;
      _changeOverlay(() => _added.add(saved));
    }),
  );

  void _openApp(StaffApplication app) => unawaited(
    _flow(() async {
      final end = await runApplicationFlow(
        context,
        ref,
        app,
        onSaved: (saved) => _changeOverlay(() {
          _edited[saved.id] = saved;
          final at = _added.indexWhere((a) => a.id == saved.id);
          if (at >= 0) _added[at] = saved;
        }),
      );
      if (!mounted) return;
      switch (end) {
        case AppFlowVersions(:final app):
          unawaited(
            context.push(Routes.staffAppVersions(app.id), extra: app.name),
          );
        case AppFlowRemoved(:final app, :final deleted):
          await umoSheetsClosed();
          if (!mounted) return;
          if (_rowsOnScreen().any((a) => a.id == app.id)) {
            setState(() => _leaving.add(app.id));
          } else {
            _left(app.id);
          }
          if (deleted) {
            showUmoToast(context, context.l10n.staffAppDeletedToast);
          }
        case null:
      }
    }),
  );

  void _left(String id) {
    _changeOverlay(() {
      _leaving.remove(id);
      _gone.add(id);
    });
    appsChanged(
      ProviderScope.containerOf(context, listen: false),
      AppsTopic.applications,
    );
  }

  void _clearSearch() {
    _search.clear();
    ref.read(staffApplicationsListProvider.notifier).search('');
    FocusScope.of(context).unfocus();
  }

  List<StaffApplication> _rowsOnScreen() {
    final page = ref.read(staffApplicationsListProvider).page;
    return page == null ? const [] : _rows(page.items);
  }

  /// The page's rows with the saves applied; the same list until either
  /// changes, so the card asks for the next page once per change.
  List<StaffApplication> _rows(List<StaffApplication> source) {
    final cache = _cache;
    if (cache != null &&
        identical(cache.source, source) &&
        cache.overlay == _overlay) {
      return cache.rows;
    }
    final ids = {for (final a in source) a.id};
    final rows = List<StaffApplication>.unmodifiable([
      for (final a in source)
        if (!_gone.contains(a.id)) _edited[a.id] ?? a,
      // New ones are last, as the list sorts by creation.
      for (final a in _added)
        if (!ids.contains(a.id) && !_gone.contains(a.id)) a,
    ]);
    _cache = (source: source, overlay: _overlay, rows: rows);
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(staffApplicationsListProvider, (previous, next) {
      final landed =
          previous != null &&
          previous.loading &&
          !next.loading &&
          next.error == null;
      if (landed && (_added.isNotEmpty || _edited.isNotEmpty)) {
        _changeOverlay(() {
          _added.clear();
          _edited.clear();
        });
      }
    });

    final l10n = context.l10n;
    final state = ref.watch(staffApplicationsListProvider);
    final notifier = ref.read(staffApplicationsListProvider.notifier);
    final canCreate = ref.watch(allowsProvider(StaffGates.appCreate)) == true;

    return TabRootScaffold.slivers(
      title: l10n.staffAppsTitle,
      // 124 pt from the top as drawn; the search's 2 pt slop sits above it.
      contentTop: 56 + 14 - UmoSearchField.hitSlop,
      onRefresh: notifier.refresh,
      trailing: [
        if (canCreate)
          UmoCircleButton(
            icon: Symbols.add_rounded,
            label: l10n.staffAppsNew,
            onTap: _newApp,
          ),
      ],
      header: [
        SliverToBoxAdapter(
          child: UmoSearchField(
            placeholder: l10n.staffAppsSearch,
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
    PagedState<StaffApplication, String> state, {
    required bool canCreate,
  }) {
    if (!state.allowed) return const [SliverToBoxAdapter(child: SizedBox())];
    final l10n = context.l10n;
    final notifier = ref.read(staffApplicationsListProvider.notifier);
    void retry() => unawaited(notifier.refresh());

    if (state.showSkeleton) {
      return [
        SliverToBoxAdapter(
          child: AppsListSkeleton(label: l10n.staffAppsLoadingA11y),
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
              onRetry: retry,
              errorTitle: l10n.staffAppsErrorTitle,
              errorBody: l10n.staffAppsErrorBody,
            ),
          ),
        ),
      ];
    }

    final page = state.page!;
    if (!state.dimmed) _shownQuery = state.query;
    final rows = _rows(page.items);
    final labels = ref.watch(staffPlatformLabelsProvider).value;

    final slivers = <Widget>[
      if (state.refreshError != null)
        SliverPadding(
          padding: const EdgeInsets.only(bottom: 14),
          sliver: SliverToBoxAdapter(
            child: InlineNotice(
              lead: state.offline
                  ? l10n.listRefreshOfflineLead
                  : l10n.listRefreshFailedLead,
              body: l10n.listRefreshStaleBody,
              actionLabel: l10n.tryAgain,
              onAction: retry,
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
            child: _FadeIn(
              key: ValueKey(('empty', query)),
              child: query.isEmpty
                  ? StateCard(
                      variant: StateCardVariant.list,
                      liveRegion: true,
                      icon: Symbols.apps_rounded,
                      title: l10n.staffAppsEmptyTitle,
                      actionLabel: canCreate ? l10n.staffAppsNew : null,
                      actionIcon: Symbols.add_rounded,
                      onAction: canCreate ? _newApp : null,
                    )
                  : StateCard(
                      variant: StateCardVariant.list,
                      liveRegion: true,
                      icon: Symbols.search_off_rounded,
                      title: l10n.listNoResults(query),
                      actionLabel: l10n.clearSearch,
                      onAction: _clearSearch,
                    ),
            ),
          ),
        ),
      );
      return slivers;
    }

    final total = page.total;
    slivers.add(
      PagedCardSliver<StaffApplication>(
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
        itemBuilder: (context, app, _) => LeavingRow(
          key: ValueKey(app.id),
          leaving: _leaving.contains(app.id),
          onLeft: () => _left(app.id),
          child: AppRow(
            app: app,
            platformLabels: labels,
            onTap: () => _openApp(app),
          ),
        ),
      ),
    );
    if (!page.hasMore && total != null) {
      final ids = {for (final a in page.items) a.id};
      final shown =
          total -
          page.items.where((a) => _gone.contains(a.id)).length +
          _added.where((a) => !ids.contains(a.id)).length;
      slivers.add(
        SliverPadding(
          padding: const EdgeInsets.only(top: 14),
          sliver: SliverToBoxAdapter(
            child: ListCountFooter(l10n.staffAppsCount(shown)),
          ),
        ),
      );
    }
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
