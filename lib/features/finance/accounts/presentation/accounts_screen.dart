import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/filter_bar.dart';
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
import 'package:umo_bars_portal/features/finance/accounts/application/accounts_export.dart';
import 'package:umo_bars_portal/features/finance/accounts/application/accounts_list.dart';
import 'package:umo_bars_portal/features/finance/accounts/data/accounts_requests.dart';
import 'package:umo_bars_portal/features/finance/accounts/presentation/account_rows.dart';
import 'package:umo_bars_portal/features/finance/accounts/presentation/account_sheet.dart';
import 'package:umo_bars_portal/features/finance/accounts/presentation/group_sheets.dart';

/// Financial accounts (`/finance/financial-accounts`, Canvas 5 Accounts),
/// pushed from the Finance hub with the tab bar kept. GET /core/ledger, 20 a
/// page, newest first; search name or code (300 ms), Filter (group and the
/// created dates, owner 2/12) with its chips, Export (EXPORT, rows only) and
/// + (CREATE). A row opens Edit account when UPDATE, DELETE or
/// VIEW_ACTIVITY_LOGS allows it. [openNew] (`?new=1`, the hub's New
/// account) opens New account once, after the first frame.
class AccountsScreen extends ConsumerStatefulWidget {
  const AccountsScreen({super.key, this.openNew = false});

  final bool openNew;

  @override
  ConsumerState<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends ConsumerState<AccountsScreen> {
  final _search = TextEditingController();
  final _leaving = <String>{};
  final _gone = <String>{};
  bool _inFlow = false;

  /// The query of the rows on screen: the empty card follows the rows while
  /// a new query loads.
  AccountsQuery? _shown;

  ProviderSubscription<bool?>? _openNewWatch;
  bool _openNewDone = false;
  ProviderContainer? _container;

  @override
  void initState() {
    super.initState();
    if (widget.openNew) {
      // Scopes may still be loading: open once CREATE is known to be there.
      _openNewWatch = ref.listenManual<bool?>(
        allowsCreateProvider(FinanceGates.accountCreate),
        (_, allowed) => _openNewOnce(allowed),
        fireImmediately: true,
      );
      // fireImmediately may have consumed the flag before the assignment.
      if (_openNewDone) {
        _openNewWatch?.close();
        _openNewWatch = null;
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _container = ProviderScope.containerOf(context, listen: false);
  }

  @override
  void dispose() {
    _openNewWatch?.close();
    // A row closed before its fade ended still owes the list its reload;
    // after this frame, as providers can't change while the tree builds.
    final container = _container;
    if (_leaving.isNotEmpty && container != null) {
      unawaited(Future.microtask(() => accountsListChanged(container)));
    }
    _search.dispose();
    super.dispose();
  }

  void _openNewOnce(bool? allowed) {
    if (allowed == null || _openNewDone) return;
    _openNewDone = true;
    _openNewWatch?.close();
    _openNewWatch = null;
    if (!allowed) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _newAccount();
    });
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

  void _newAccount() => unawaited(_flow(() => _runAccount(null)));

  void _openAccount(FinancialAccount account) =>
      unawaited(_flow(() => _runAccount(account)));

  Future<void> _runAccount(FinancialAccount? account) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final result = await runAccountFlow(context, ref, account: account);
    if (result == null) return;
    switch (result.change) {
      case AccountChange.added || AccountChange.updated:
        if (!mounted) return;
        showUmoToast(
          context,
          result.change == AccountChange.added
              ? context.l10n.finAccountCreatedToast
              : context.l10n.finAccountUpdatedToast,
        );
      case AccountChange.deleted || AccountChange.gone:
        if (!mounted) {
          accountsListChanged(container);
          return;
        }
        // The row leaves once the passcode sheet is down, with the toast.
        await umoSheetsClosed();
        if (!mounted) {
          accountsListChanged(container);
          return;
        }
        final id = result.account.id;
        final visible = ref
            .read(accountsListProvider)
            .items
            .any((a) => a.id == id && !_gone.contains(id));
        if (visible) {
          setState(() => _leaving.add(id));
          unawaited(_afterFade(id));
        } else {
          accountsListChanged(container);
        }
        showUmoToast(
          context,
          result.change == AccountChange.deleted
              ? context.l10n.finAccountDeletedToast
              : context.l10n.finAlreadyDeleted,
        );
    }
  }

  Future<void> _afterFade(String id) async {
    if (!UmoMotion.reduced(context)) {
      await Future<void>.delayed(UmoMotion.close);
    }
    if (!mounted) return;
    setState(() {
      _leaving.remove(id);
      _gone.add(id);
    });
    final container = _container;
    if (container != null) accountsListChanged(container);
  }

  void _clearSearch() {
    _search.clear();
    ref.read(accountsSearchProvider.notifier).set('');
    FocusScope.of(context).unfocus();
  }

  void _clearAll() {
    _clearSearch();
    ref.read(accountsFiltersProvider.notifier).clear();
  }

  Future<void> _openFilters() => _flow(() async {
    final list = ref.read(accountsListProvider);
    final notifier = ref.read(accountsListProvider.notifier);
    final result = await showAccountsFilterSheet(
      context,
      applied: ref.read(accountsFiltersProvider),
      search: list.query.search,
      appliedCount: list.dimmed || list.page == null ? null : list.total,
      count: notifier.count,
    );
    if (!mounted || result == null) return;
    ref.read(accountsFiltersProvider.notifier).apply(result);
  });

  @override
  Widget build(BuildContext context) {
    ref.listen(activeBusinessIdProvider, (previous, next) {
      if (previous == next || (_leaving.isEmpty && _gone.isEmpty)) return;
      setState(() {
        _leaving.clear();
        _gone.clear();
      });
    });
    ref.listen(accountsListProvider, (previous, next) {
      // A fresh page 1 no longer holds the deleted rows.
      final landed =
          previous != null &&
          previous.loading &&
          !next.loading &&
          next.error == null;
      if (landed && _gone.isNotEmpty && _leaving.isEmpty) {
        setState(_gone.clear);
      }
    });

    final l10n = context.l10n;
    final state = ref.watch(accountsListProvider);
    final notifier = ref.read(accountsListProvider.notifier);
    final canCreate =
        ref.watch(allowsCreateProvider(FinanceGates.accountCreate)) == true;
    final canExport =
        ref.watch(allowsProvider(FinanceGates.accountExport)) == true;
    final canUpdate =
        ref.watch(allowsProvider(FinanceGates.accountUpdate)) == true;
    final opens =
        canUpdate ||
        ref.watch(allowsProvider(FinanceGates.accountDelete)) == true ||
        ref.watch(allowsProvider(FinanceGates.accountActivity)) == true;
    // The groups load while the list shows, so the filter opens full.
    ref.listen(ledgerGroupsProvider(LedgerGroupScope.all), (_, _) {});

    final body = _body(
      state,
      canCreate: canCreate,
      canUpdate: canUpdate,
      opens: opens,
    );

    return PushedScaffold.slivers(
      title: l10n.finFinancialAccounts,
      backLabel: l10n.backTo(l10n.tabFinance),
      // Blocks are 14 apart on the board; the search's and chips' boxes
      // reach past their drawings (see _Header).
      spacing: 10,
      onRefresh: notifier.refresh,
      actions: [
        if (canExport && body.hasRows)
          Builder(
            builder: (button) => UmoCircleButton.compact(
              icon: Symbols.ios_share_rounded,
              label: l10n.finExportFinancialAccounts,
              onTap: () => unawaited(exportAccounts(button, ref)),
            ),
          ),
        if (canCreate)
          UmoCircleButton.compact(
            icon: Symbols.add_rounded,
            label: l10n.newAccount,
            onTap: _newAccount,
          ),
      ],
      slivers: [
        SliverToBoxAdapter(
          child: _Header(
            searchController: _search,
            onSearch: ref.read(accountsSearchProvider.notifier).set,
            onFilter: () => unawaited(_openFilters()),
          ),
        ),
        SliverMainAxisGroup(slivers: body.slivers),
      ],
    );
  }

  ({List<Widget> slivers, bool hasRows}) _body(
    PagedState<FinancialAccount, AccountsQuery> state, {
    required bool canCreate,
    required bool canUpdate,
    required bool opens,
  }) {
    const none = (slivers: <Widget>[SliverToBoxAdapter()], hasRows: false);
    if (!state.allowed) return none;
    final l10n = context.l10n;
    final notifier = ref.read(accountsListProvider.notifier);
    void retry() => unawaited(notifier.refresh());

    if (state.showSkeleton) {
      return (
        slivers: [
          SliverToBoxAdapter(
            child: ListSkeleton(label: l10n.listLoadingA11y, rows: 6),
          ),
        ],
        hasRows: false,
      );
    }
    if (state.showError) {
      return (
        slivers: [
          SliverToBoxAdapter(
            child: _FadeIn(
              key: ValueKey(('error', state.offline)),
              child: ErrorStateView(
                error: state.error!,
                onRetry: retry,
                offlineBody: l10n.finAccountsOfflineBody,
                variant: StateCardVariant.list,
              ),
            ),
          ),
        ],
        hasRows: false,
      );
    }

    final page = state.page!;
    if (!state.dimmed) _shown = state.query;
    final shown = _shown ?? state.query;
    final businessId = ref.watch(activeBusinessIdProvider);

    final slivers = <Widget>[
      if (state.refreshError != null)
        SliverPadding(
          padding: const EdgeInsets.only(bottom: 14),
          sliver: SliverToBoxAdapter(
            child: _FadeIn(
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
        ),
    ];

    final rows = [
      for (final a in page.items)
        if (!_gone.contains(a.id)) a,
    ];
    if (rows.isEmpty && !(page.items.isNotEmpty && page.hasMore)) {
      slivers.add(
        SliverToBoxAdapter(
          child: DimWhileLoading(
            loading: state.dimmed,
            child: _FadeIn(
              key: ValueKey(('empty', shown)),
              child: shown.isPlain
                  ? StateCard(
                      variant: StateCardVariant.list,
                      liveRegion: true,
                      icon: Symbols.account_balance_rounded,
                      title: l10n.finAccountsEmptyTitle,
                      body: l10n.finAccountsEmptyBody,
                      actionLabel: canCreate ? l10n.newAccount : null,
                      onAction: canCreate ? _newAccount : null,
                    )
                  : _NoMatchCard(
                      actionLabel: shown.filters.isEmpty
                          ? l10n.clearSearch
                          : l10n.finClearSearchAndFilter,
                      onAction: shown.filters.isEmpty
                          ? _clearSearch
                          : _clearAll,
                    ),
            ),
          ),
        ),
      );
      return (slivers: slivers, hasRows: false);
    }

    slivers.add(
      PagedCardSliver<FinancialAccount>(
        // A new business replays the rows' fade-in.
        key: ValueKey(('accounts', businessId)),
        page: rows.length == page.items.length
            ? page
            : PagedItems(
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
        itemBuilder: (context, account, _) {
          final tappable =
              opens && account.id.isNotEmpty && !account.systemGenerated;
          return AccountRow(
            key: ValueKey(account.id),
            account: account,
            editable: canUpdate,
            leaving: _leaving.contains(account.id),
            onTap: tappable ? () => _openAccount(account) : null,
          );
        },
      ),
    );
    if (!page.hasMore && page.total != null) {
      slivers.add(
        SliverPadding(
          // 14 under the card, less the count line's own 2.
          padding: const EdgeInsets.only(top: 12),
          sliver: SliverToBoxAdapter(
            child: DimWhileLoading(
              loading: state.dimmed,
              child: AccountsCountLine(count: page.total!),
            ),
          ),
        ),
      );
    }
    return (slivers: slivers, hasRows: !state.dimmed && rows.isNotEmpty);
  }
}

/// The block above the list (Canvas 5 Accounts): the search with the
/// filter button 8 pt to its right, then the applied chips (the group, the
/// created dates).
///
/// The board puts blocks 14 apart. The search is a 48 pt box around its
/// 44 pt drawing and the chips 48 around 40, so the gaps here are shorter
/// by those slops; the scaffold adds 10 above and below.
class _Header extends ConsumerWidget {
  const _Header({
    required this.searchController,
    required this.onSearch,
    required this.onFilter,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filters = ref.watch(accountsFiltersProvider);
    final notifier = ref.read(accountsFiltersProvider.notifier);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final f = UmoDateFormat.of(context);

    final chips = <AppliedFilter>[
      if (filters.group case final group?)
        AppliedFilter(
          label: group.name,
          semanticLabel: l10n.removeFilterA11y(group.name),
          onRemove: () => notifier.apply(filters.copyWith(group: null)),
        ),
      if (filters.hasDates)
        AppliedFilter(
          label: l10n.finCreatedChip(filters.created!.label(f)),
          semanticLabel: l10n.removeFilterA11y(
            l10n.finCreatedChip(filters.created!.label(f)),
          ),
          onRemove: () => notifier.apply(filters.copyWith(created: null)),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 12 pt from the title's line to the search's 48 pt box (14 to its
        // drawing).
        const SizedBox(height: 2),
        Row(
          spacing: 4,
          children: [
            Expanded(
              child: UmoSearchField(
                controller: searchController,
                placeholder: l10n.finSearchNameOrCode,
                clearLabel: l10n.clearSearch,
                onQuery: onSearch,
              ),
            ),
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
          onClearAll: notifier.clear,
          showClearAll: false,
          filters: chips,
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

/// "No accounts match" (Canvas 5 .noMatch): the list card, padding 32 24,
/// gap 10: search_off 44 #A1A1AA, the 20/25 title, then the .tlink.
class _NoMatchCard extends StatelessWidget {
  const _NoMatchCard({required this.actionLabel, required this.onAction});

  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return UmoCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10 - 2,
        children: [
          StateCard(
            variant: StateCardVariant.list,
            bare: true,
            liveRegion: true,
            icon: Symbols.search_off_rounded,
            title: context.l10n.finAccountsNoMatch,
          ),
          UmoTextButton(
            label: actionLabel,
            fontSize: 15,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            onPressed: onAction,
          ),
        ],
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
