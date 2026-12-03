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
import 'package:umo_bars_portal/core/widgets/controls/segmented_control.dart';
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
import 'package:umo_bars_portal/features/staff/apps/versions/version_row.dart';
import 'package:umo_bars_portal/features/staff/apps/versions/version_sheet.dart';
import 'package:umo_bars_portal/features/staff/apps/versions/versions_controller.dart';
import 'package:umo_bars_portal/features/staff/shared/application/staff_lookups.dart';

/// An application's versions (Routes.staffAppVersions, Canvas 8
/// AppVersions), pushed in the Apps branch with the tab bar kept: the large
/// title "Versions" over the app's name, the Version policy | Version
/// allowance segments (each its own list, kept while the other shows), the
/// search, the rules in one card and the count. [tab] opens a segment;
/// without [appName] the name is read by id. + (CREATE) adds a rule to the
/// segment on screen.
class AppVersionsScreen extends ConsumerStatefulWidget {
  const AppVersionsScreen({
    super.key,
    required this.appId,
    this.tab,
    this.appName,
  });

  final String appId;
  final VersionKind? tab;
  final String? appName;

  @override
  ConsumerState<AppVersionsScreen> createState() => _AppVersionsScreenState();
}

class _AppVersionsScreenState extends ConsumerState<AppVersionsScreen> {
  final _search = TextEditingController();
  late VersionKind _kind = widget.tab ?? VersionKind.policy;

  // Only segments that have been shown are loaded; once shown, a segment's
  // list (and, for allowances, the target names) lives with the screen.
  late final _opened = <VersionKind>{_kind};

  // Activate / Deactivate shows at once; deleted rows fade out and stay
  // hidden. Cleared when its segment's page 1 lands.
  final _edited = <String, VersionRule>{};
  final _leaving = <String>{};
  final _gone = <String>{};
  int _overlay = 0;
  final _shownQuery = <VersionKind, String>{};
  bool _inFlow = false;

  ({List<VersionRule> source, int overlay, List<VersionRule> rows})? _cache;

  VersionsKey _key(VersionKind kind) => (appId: widget.appId, kind: kind);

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

  void _pickSegment(VersionKind kind) {
    if (kind == _kind) return;
    // Switching clears the search (board); each list keeps its rows.
    _search.clear();
    FocusScope.of(context).unfocus();
    for (final k in _opened) {
      ref.read(staffVersionsListProvider(_key(k)).notifier).search('');
    }
    final reopened = _opened.contains(kind);
    setState(() {
      _kind = kind;
      _opened.add(kind);
    });
    if (kind == VersionKind.allowance && reopened) {
      final page = ref.read(staffVersionsListProvider(_key(kind))).page;
      if (page != null) {
        unawaited(
          ref
              .read(staffAllowanceNamesProvider(widget.appId).notifier)
              .resolve(page.items.whereType<VersionAllowance>()),
        );
      }
    }
  }

  void _newRule() =>
      unawaited(context.push(Routes.staffVersionNew(widget.appId, _kind)));

  void _openRule(VersionRule rule) => unawaited(
    _flow(() async {
      final end = await runVersionFlow(
        context,
        ref,
        rule,
        appId: widget.appId,
        onChanged: (updated) =>
            _changeOverlay(() => _edited[updated.id] = updated),
      );
      if (!mounted) return;
      switch (end) {
        case VersionFlowEdit(:final rule):
          unawaited(
            context.push(
              Routes.staffVersionEdit(widget.appId, rule.kind, rule.id),
              extra: rule,
            ),
          );
        case VersionFlowRemoved(:final rule, :final deleted):
          await umoSheetsClosed();
          if (!mounted) return;
          final onScreen = _rowsOnScreen(rule.kind).any((r) => r.id == rule.id);
          if (onScreen && rule.kind == _kind) {
            setState(() => _leaving.add(rule.id));
          } else {
            _left(rule.id);
          }
          if (deleted) {
            final l10n = context.l10n;
            showUmoToast(
              context,
              rule.kind == VersionKind.policy
                  ? l10n.staffVersionPolicyDeletedToast
                  : l10n.staffVersionAllowanceDeletedToast,
            );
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
      AppsTopic.versions,
    );
  }

  void _clearSearch() {
    _search.clear();
    ref.read(staffVersionsListProvider(_key(_kind)).notifier).search('');
    FocusScope.of(context).unfocus();
  }

  Future<void> _refresh() async {
    if (_kind == VersionKind.allowance) {
      ref.read(staffAllowanceNamesProvider(widget.appId).notifier).forget();
    }
    await ref.read(staffVersionsListProvider(_key(_kind)).notifier).refresh();
  }

  List<VersionRule> _rowsOnScreen(VersionKind kind) {
    final page = ref.read(staffVersionsListProvider(_key(kind))).page;
    return page == null ? const [] : _rows(page.items);
  }

  List<VersionRule> _rows(List<VersionRule> source) {
    final cache = _cache;
    if (cache != null &&
        identical(cache.source, source) &&
        cache.overlay == _overlay) {
      return cache.rows;
    }
    final rows = List<VersionRule>.unmodifiable([
      for (final r in source)
        if (!_gone.contains(r.id)) _edited[r.id] ?? r,
    ]);
    _cache = (source: source, overlay: _overlay, rows: rows);
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    if (_opened.contains(VersionKind.allowance)) {
      ref.listen(staffAllowanceNamesProvider(widget.appId), (_, _) {});
    }
    for (final kind in _opened) {
      ref.listen(staffVersionsListProvider(_key(kind)), (previous, next) {
        final landed =
            previous != null &&
            previous.loading &&
            !next.loading &&
            next.error == null;
        if (landed && _edited.values.any((r) => r.kind == kind)) {
          _changeOverlay(() => _edited.removeWhere((_, r) => r.kind == kind));
        }
        if (kind == VersionKind.allowance && next.page != null) {
          unawaited(
            ref
                .read(staffAllowanceNamesProvider(widget.appId).notifier)
                .resolve(next.items.whereType<VersionAllowance>()),
          );
        }
      });
    }

    final l10n = context.l10n;
    final state = ref.watch(staffVersionsListProvider(_key(_kind)));
    final notifier = ref.read(staffVersionsListProvider(_key(_kind)).notifier);
    final canCreate = ref.watch(allowsProvider(StaffGates.appCreate)) == true;
    final name =
        widget.appName ??
        ref.watch(staffApplicationProvider(widget.appId)).value?.name;
    final addLabel = _kind == VersionKind.policy
        ? l10n.staffVersionAddPolicy
        : l10n.staffVersionAddAllowance;

    return PushedScaffold.slivers(
      title: l10n.staffAppVersions,
      subtitle: name,
      subtitleGap: 4,
      backLabel: l10n.staffVersionsBack,
      spacing: 14,
      onRefresh: _refresh,
      actions: [
        if (canCreate)
          UmoCircleButton.compact(
            icon: Symbols.add_rounded,
            label: addLabel,
            onTap: _newRule,
          ),
      ],
      slivers: [
        // One group, so the search's 2 pt slop can reach into the 14 pt
        // gaps around it.
        SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: UmoSegmentedControl<VersionKind>(
                semanticLabel: l10n.staffVersionsSegmentsA11y,
                segments: [
                  (VersionKind.policy, l10n.staffVersionPolicy),
                  (VersionKind.allowance, l10n.staffVersionAllowance),
                ],
                value: _kind,
                onChanged: _pickSegment,
                minHeight: 44,
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: 14 - UmoSearchField.hitSlop),
            ),
            SliverToBoxAdapter(
              child: UmoSearchField(
                placeholder: l10n.staffVersionsSearch,
                controller: _search,
                onQuery: notifier.search,
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: 14 - UmoSearchField.hitSlop),
            ),
            SliverMainAxisGroup(
              key: ValueKey(_kind),
              slivers: _body(state, canCreate: canCreate, addLabel: addLabel),
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _body(
    PagedState<VersionRule, String> state, {
    required bool canCreate,
    required String addLabel,
  }) {
    if (!state.allowed) return const [SliverToBoxAdapter(child: SizedBox())];
    final l10n = context.l10n;
    final notifier = ref.read(staffVersionsListProvider(_key(_kind)).notifier);
    void retry() => unawaited(_refresh());
    final policy = _kind == VersionKind.policy;

    if (state.showSkeleton) {
      return [
        SliverToBoxAdapter(
          child: AppsListSkeleton(
            label: l10n.staffVersionsLoadingA11y,
            tile: false,
            chips: true,
          ),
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
              errorTitle: l10n.staffVersionsErrorTitle,
            ),
          ),
        ),
      ];
    }

    final page = state.page!;
    if (!state.dimmed) _shownQuery[_kind] = state.query;
    final rows = _rows(page.items);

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
      final query = _shownQuery[_kind] ?? '';
      slivers.add(
        SliverToBoxAdapter(
          child: DimWhileLoading(
            loading: state.dimmed,
            child: _FadeIn(
              key: ValueKey(('empty', _kind, query)),
              child: query.isEmpty
                  ? StateCard(
                      variant: StateCardVariant.list,
                      liveRegion: true,
                      icon: Symbols.rule_rounded,
                      title: policy
                          ? l10n.staffVersionNoPolicies
                          : l10n.staffVersionNoAllowances,
                      actionLabel: canCreate ? addLabel : null,
                      actionIcon: Symbols.add_rounded,
                      onAction: canCreate ? _newRule : null,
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

    final scopes = policy ? null : ref.watch(staffScopeTypesProvider).value;
    final names = policy
        ? const <TargetKey, String>{}
        : ref.watch(staffAllowanceNamesProvider(widget.appId));

    slivers.add(
      PagedCardSliver<VersionRule>(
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
        itemBuilder: (context, rule, _) {
          String? scopeLabel;
          String? target;
          if (rule case final VersionAllowance a) {
            scopeLabel = scopes
                ?.where((s) => s.id == a.scope)
                .map((s) => s.name)
                .firstOrNull;
            target = names[(scope: a.scope, id: a.scopeId)];
          }
          return LeavingRow(
            key: ValueKey(rule.id),
            leaving: _leaving.contains(rule.id),
            onLeft: () => _left(rule.id),
            child: VersionRow(
              rule: rule,
              scopeLabel: scopeLabel,
              targetName: target,
              onTap: () => _openRule(rule),
            ),
          );
        },
      ),
    );
    final total = page.total;
    if (!page.hasMore && total != null) {
      final shown =
          total - page.items.where((r) => _gone.contains(r.id)).length;
      slivers.add(
        SliverPadding(
          padding: const EdgeInsets.only(top: 14),
          sliver: SliverToBoxAdapter(
            child: ListCountFooter(
              policy
                  ? l10n.staffVersionPoliciesCount(shown)
                  : l10n.staffVersionAllowancesCount(shown),
            ),
          ),
        ),
      );
    }
    return slivers;
  }
}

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
