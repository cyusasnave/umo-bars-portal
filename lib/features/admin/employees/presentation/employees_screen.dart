import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart'
    hide Employee, employeesProvider;
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_picker_sheet.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/list_count_footer.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/admin/employees/application/employees_list.dart';
import 'package:umo_bars_portal/features/admin/employees/presentation/employee_rows.dart';
import 'package:umo_bars_portal/features/admin/employees/presentation/employee_sheet.dart';
import 'package:umo_bars_portal/features/admin/shared/application/admin_signals.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';

/// Employees (Canvas 7), pushed from the Admin hub at `/admin/employees`;
/// the tab bar stays with Admin selected.
///
/// - Bar: back to Administration; person_add (READ + CREATE) opens New
///   employee, which closes back here with its toast.
/// - The Role permissions row, the period (All time by default, kept per
///   user and business for the session, on the calendar date), the search
///   (300 ms; cleared each time the screen opens), then everyone who can
///   use the active business, newest first, 20 a page, and the count from
///   `totalElements`. Search and period are sent together (portal parity).
/// - A row opens the employee sheet (Edit, Manage business access, Lock /
///   Unlock account, Delete employee).
///
/// A business switch keeps the period and search and reloads the list.
class EmployeesScreen extends ConsumerStatefulWidget {
  const EmployeesScreen({super.key});

  @override
  ConsumerState<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends ConsumerState<EmployeesScreen> {
  final _search = TextEditingController();

  /// Rows fading out after a delete (or a 404), then rows gone until the
  /// list's next page 1 lands.
  final _leaving = <String>{};
  final _gone = <String>{};

  /// Lock state set by a lock or unlock until the reload shows it.
  final _locked = <String, bool>{};
  bool _inFlow = false;

  /// Writes made here, and how many there were when the page 1 in flight
  /// was asked for. A reload can join a page 1 asked for before a later
  /// write; its rows don't show that write, so they keep the overrides
  /// above and page 1 is asked for again.
  int _writes = 0;
  int _loadFrom = 0;

  /// The query of the rows on screen: the empty card follows the rows while
  /// a new query loads.
  EmployeesQuery? _shown;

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

  void _newEmployee() => unawaited(context.push(Routes.adminEmployeeNew));

  void _openRoles() => unawaited(context.push(Routes.adminRoles));

  void _openEmployee(Employee employee) => unawaited(
    _flow(() async {
      final container = ProviderScope.containerOf(context, listen: false);
      final removed = await runEmployeeFlow(
        context,
        ref,
        employee,
        onLockChanged: (updated) {
          _writes++;
          if (mounted) setState(() => _locked[updated.id] = updated.locked);
        },
      );
      if (removed == null) return;
      // Orders' Server filter drops the employee now: the list reload waits
      // for the row to close, which a pop or a business switch can cut off.
      container.invalidate(sellersProvider);
      if (!mounted) {
        container.afterEmployeeChange();
        return;
      }
      // The row leaves once the passcode sheet is down, with the toast.
      await umoSheetsClosed();
      if (!mounted) {
        container.afterEmployeeChange();
        return;
      }
      final id = removed.employee.id;
      final visible = ref
          .read(employeesListProvider)
          .items
          .any((e) => e.id == id && !_gone.contains(id));
      if (visible) {
        setState(() => _leaving.add(id));
      } else {
        _left(id);
      }
      showUmoToast(
        context,
        removed.deleted ? context.l10n.empDeletedToast : context.l10n.empGone,
      );
    }),
  );

  /// The row has closed: it stays out until page 1 lands again.
  void _left(String id) {
    _writes++;
    if (mounted) {
      setState(() {
        _leaving.remove(id);
        _gone.add(id);
      });
    }
    ref.afterEmployeeChange();
  }

  /// The period sheet (All time first). Closes on a business switch; a pick
  /// made for the old business is dropped.
  Future<void> _pickPeriod() async {
    final businessId = ref.read(activeBusinessIdProvider);
    final navigator = Navigator.of(context, rootNavigator: true);
    final today = employeesToday();
    final current = ref.read(employeesPeriodProvider).rebase(today);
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
        presets: PeriodPreset.reports,
      );
    } finally {
      open = false;
      switched.close();
    }
    if (!mounted || picked == null || picked == current) return;
    if (ref.read(activeBusinessIdProvider) != businessId) return;
    ref.read(employeesPeriodProvider.notifier).select(picked);
  }

  void _clearSearchAndPeriod() {
    ref.read(employeesPeriodProvider.notifier).reset();
    _search.clear();
    ref.read(employeesListProvider.notifier).clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(activeBusinessIdProvider, (previous, next) {
      if (previous == next) return;
      _loadFrom = _writes;
      if (_leaving.isEmpty && _gone.isEmpty && _locked.isEmpty) return;
      setState(() {
        _leaving.clear();
        _gone.clear();
        _locked.clear();
      });
    });
    // A fresh page 1 shows the server's state: what a lock or delete set
    // here is no longer needed.
    ref.listen(employeesListProvider, (previous, next) {
      if (next.loading && !(previous?.loading ?? false)) _loadFrom = _writes;
      final landed =
          previous != null &&
          previous.loading &&
          !next.loading &&
          next.error == null &&
          next.page != null;
      if (!landed) return;
      if (_loadFrom != _writes) {
        // These rows were asked for before the last write.
        scheduleMicrotask(() {
          if (!mounted) return;
          unawaited(ref.read(employeesListProvider.notifier).refresh());
        });
        return;
      }
      // A closing row this page dropped never reports back.
      final ids = {for (final e in next.page!.items) e.id};
      final dropped = _leaving.where((id) => !ids.contains(id)).toList();
      if (_gone.isEmpty && _locked.isEmpty && dropped.isEmpty) return;
      setState(() {
        _leaving.removeAll(dropped);
        _gone.removeWhere((id) => !_leaving.contains(id));
        _locked.clear();
      });
    });

    final l10n = context.l10n;
    final state = ref.watch(employeesListProvider);
    final notifier = ref.read(employeesListProvider.notifier);
    final canCreate =
        ref.watch(allowsCreateProvider(AdminGates.newEmployee)) == true;
    final today = employeesToday();
    final period = ref.watch(employeesPeriodProvider).rebase(today);

    return PushedScaffold.slivers(
      title: l10n.admEmployees,
      backLabel: l10n.backTo(l10n.titleAdministration),
      // Canvas 7 puts blocks 14 apart; the period button and the search are
      // 48 pt boxes around 44 pt drawings (2 pt slop each side).
      spacing: 14 - UmoSearchField.hitSlop,
      onRefresh: notifier.refresh,
      actions: [
        if (canCreate)
          UmoCircleButton.compact(
            icon: Symbols.person_add_rounded,
            label: l10n.admNewEmployeeA11y,
            onTap: _newEmployee,
          ),
      ],
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: UmoSearchField.hitSlop),
              UmoGroupedCard(
                children: [
                  UmoListRow(
                    title: l10n.empRolePermissions,
                    leading: const RowIcon.tile(Symbols.shield_person_rounded),
                    titleWeight: FontWeight.w500,
                    chevron: true,
                    minHeight: 56,
                    padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
                    onTap: _openRoles,
                  ),
                ],
              ),
              // 12 pt from the card to the period drawing, 8 from it to the
              // search drawing (the board's −2 / −6 margins).
              const SizedBox(height: 12 - UmoSearchField.hitSlop),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: PeriodButton(
                  period: period,
                  onTap: () => unawaited(_pickPeriod()),
                  placement: PeriodButtonPlacement.leading,
                  currentYear: today.year,
                ),
              ),
              const SizedBox(height: 8 - 2 * UmoSearchField.hitSlop),
              UmoSearchField(
                controller: _search,
                placeholder: l10n.empSearch,
                clearLabel: l10n.clearSearch,
                onQuery: notifier.search,
              ),
            ],
          ),
        ),
        SliverMainAxisGroup(slivers: _body(state)),
      ],
    );
  }

  List<Widget> _body(PagedState<Employee, EmployeesQuery> state) {
    final l10n = context.l10n;
    final notifier = ref.read(employeesListProvider.notifier);

    if (!state.allowed) return const [];
    if (state.showSkeleton) {
      return [
        SliverToBoxAdapter(
          child: _EmployeesSkeleton(label: l10n.empLoadingA11y),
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
              onRetry: () => unawaited(notifier.refresh()),
              errorTitle: l10n.empLoadError,
              offlineBody: l10n.empOfflineBody,
            ),
          ),
        ),
      ];
    }

    if (!state.dimmed) _shown = state.query;
    final shown = _shown ?? state.query;
    final businessId = ref.watch(activeBusinessIdProvider);
    final rows = state.page!;
    final kept = [
      for (final e in rows.items)
        if (!_gone.contains(e.id)) e,
    ];
    // The same list while nothing is gone, so the card's next-page request
    // isn't asked again on every rebuild.
    final items = kept.length == rows.items.length ? rows.items : kept;

    final notice = state.refreshError;
    final slivers = <Widget>[
      if (notice != null)
        SliverPadding(
          padding: const EdgeInsets.only(bottom: 14),
          sliver: SliverToBoxAdapter(
            child: _FadeIn(
              child: InlineNotice(
                lead: isOfflineError(notice)
                    ? l10n.listRefreshOfflineLead
                    : l10n.listRefreshFailedLead,
                body: l10n.listRefreshStaleBody,
                actionLabel: l10n.tryAgain,
                onAction: () => unawaited(notifier.refresh()),
              ),
            ),
          ),
        ),
    ];

    if (items.isEmpty && !(rows.items.isNotEmpty && rows.hasMore)) {
      final searched = shown.hasSearch;
      final filtered = searched || shown.hasPeriod;
      slivers.add(
        SliverToBoxAdapter(
          child: DimWhileLoading(
            loading: state.dimmed,
            child: _FadeIn(
              key: ValueKey(('empty', shown.search, shown.hasPeriod)),
              child: StateCard(
                variant: StateCardVariant.list,
                liveRegion: true,
                icon: Symbols.search_off_rounded,
                title: searched
                    ? l10n.listNoResults(shown.search)
                    : shown.hasPeriod
                    ? l10n.empEmptyPeriod
                    : l10n.empEmptyTitle,
                actionLabel: filtered ? l10n.empClearSearchAndPeriod : null,
                onAction: filtered ? _clearSearchAndPeriod : null,
              ),
            ),
          ),
        ),
      );
      return slivers;
    }

    final total = rows.total;
    final gone = rows.items.length - kept.length;
    final moreError = rows.loadMoreError;
    // The count sits right under the card and "Loading more" or the Retry
    // line under the count, so the card draws no footer of its own.
    final Widget? more = moreError != null
        ? InlineRetry(
            message: l10n.listLoadMoreFailed,
            retryLabel: l10n.retry,
            onRetry: () => unawaited(notifier.retryMore()),
            center: true,
          )
        : rows.loadingMore
        ? const LoadingMoreRow(padding: EdgeInsets.zero)
        : null;
    slivers.addAll([
      PagedCardSliver<Employee>(
        // A new business replays the rows' fade-in.
        key: ValueKey(('employees', businessId)),
        page: PagedItems(
          items: items,
          nextPage: rows.nextPage,
          hasMore: rows.hasMore,
          total: rows.total,
        ),
        dimmed: state.dimmed,
        onLoadMore: more == null ? () => unawaited(notifier.loadMore()) : null,
        itemBuilder: (context, row, _) {
          final employee = _withLock(row);
          return EmployeeRow(
            key: ValueKey(employee.id),
            employee: employee,
            leaving: _leaving.contains(employee.id),
            onLeft: () => _left(employee.id),
            onTap: employee.id.isEmpty ? null : () => _openEmployee(employee),
          );
        },
      ),
      if (total != null || more != null)
        SliverToBoxAdapter(
          child: DimWhileLoading(
            loading: state.dimmed,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (total != null)
                  // Read after each reload ("6 employees").
                  Semantics(
                    liveRegion: true,
                    child: ListCountFooter(
                      l10n.empCount((total - gone).clamp(0, total)),
                    ),
                  ),
                if (more != null)
                  Padding(
                    // 16 pt under the card, or 8 under the count's own 8.
                    padding: EdgeInsets.only(top: total == null ? 16 : 8),
                    child: more,
                  ),
              ],
            ),
          ),
        ),
    ]);
    return slivers;
  }

  Employee _withLock(Employee employee) {
    final locked = _locked[employee.id];
    return locked == null || locked == employee.locked
        ? employee
        : employee.copyWith(locked: locked);
  }
}

/// The first-load skeleton: [ListSkeleton]'s avatar rows plus the status
/// chip line, so each row is as tall as the [EmployeeRow] that replaces it.
class _EmployeesSkeleton extends StatelessWidget {
  const _EmployeesSkeleton({required this.label});

  final String label;

  static const _rows = 5;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: UmoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < _rows; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: UmoColors.hairline,
                  ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    spacing: 12,
                    children: [
                      Skeleton(width: 40, height: 40, radius: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 8,
                          children: [
                            FractionallySizedBox(
                              widthFactor: 0.55,
                              child: Skeleton(height: 14),
                            ),
                            FractionallySizedBox(
                              widthFactor: 0.40,
                              child: Skeleton(height: 12),
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: 4),
                              child: Skeleton(
                                width: 56,
                                height: 22,
                                radius: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
