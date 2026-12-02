import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/inventory/suppliers/application/suppliers.dart';
import 'package:umo_bars_portal/features/inventory/suppliers/presentation/supplier_form_sheet.dart';
import 'package:umo_bars_portal/features/inventory/suppliers/presentation/supplier_rows.dart';
import 'package:umo_bars_portal/features/inventory/suppliers/presentation/supplier_sheet.dart';

/// Suppliers (`Routes.suppliers`, Canvas 4), pushed from the Purchases bar;
/// the tab bar stays with Inventory selected. The server's paged list,
/// newest first, searched on the server 300 ms after typing (name, phone,
/// TIN, email). A row opens the Supplier sheet; "+" (CREATE) the Add
/// supplier form.
class SuppliersScreen extends ConsumerStatefulWidget {
  const SuppliersScreen({super.key});

  @override
  ConsumerState<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends ConsumerState<SuppliersScreen> {
  final _search = TextEditingController();

  // Saves show at once, before page 1 comes back: added suppliers on top
  // (unsearched list only) and edited values in place. Both clear when a
  // page 1 lands. Deleted rows fade out ([_leaving]) and stay hidden.
  final _added = <Supplier>[];
  final _edited = <String, Supplier>{};
  final _leaving = <String>{};
  final _gone = <String>{};
  int _overlay = 0;

  /// The query the rows on screen were asked with (the new one may still be
  /// loading behind them, dimmed).
  String _shownQuery = '';

  bool _inFlow = false;

  ({List<Supplier> source, int overlay, List<Supplier> rows})? _cache;

  ProviderContainer? _container;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _container = ProviderScope.containerOf(context, listen: false);
  }

  @override
  void dispose() {
    // A row closed before its fade ended still owes page 1 its reload;
    // after this frame, as providers can't change while the tree builds.
    final container = _container;
    if (_leaving.isNotEmpty && container != null) {
      unawaited(Future.microtask(() => suppliersListChanged(container)));
    }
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

  void _newSupplier() => unawaited(
    _flow(() async {
      final saved = await showSupplierFormSheet(context);
      if (saved == null || _shownQuery.isNotEmpty) return;
      _changeOverlay(() => _added.insert(0, saved));
    }),
  );

  void _openSupplier(Supplier supplier) => unawaited(
    _flow(() async {
      final container = ProviderScope.containerOf(context, listen: false);
      final removed = await runSupplierFlow(
        context,
        ref,
        supplier,
        onSaved: (saved) => _changeOverlay(() {
          _edited[saved.id] = saved;
          final at = _added.indexWhere((s) => s.id == saved.id);
          if (at >= 0) _added[at] = saved;
        }),
      );
      if (removed == null) return;
      // The Purchases filter and the purchase form's picker drop it now,
      // whatever happens to this screen.
      container.invalidate(suppliersProvider);
      if (!mounted) {
        suppliersListChanged(container);
        return;
      }
      // The row leaves once the passcode sheet is down, with the toast.
      await umoSheetsClosed();
      if (!mounted) {
        suppliersListChanged(container);
        return;
      }
      final id = removed.supplier.id;
      if (_rowsOnScreen().any((s) => s.id == id)) {
        setState(() => _leaving.add(id));
      } else {
        _left(id);
      }
      if (removed.deleted) {
        showUmoToast(
          context,
          context.l10n.deletedNameToast(removed.supplier.name),
        );
      }
    }),
  );

  void _left(String id) {
    _changeOverlay(() {
      _leaving.remove(id);
      _gone.add(id);
    });
    final container = _container;
    if (container != null) suppliersListChanged(container);
  }

  void _clearSearch() {
    _search.clear();
    FocusScope.of(context).unfocus();
  }

  List<Supplier> _rowsOnScreen() {
    final page = ref.read(suppliersListProvider).page;
    return page == null ? const [] : _rows(page.items);
  }

  /// The page's rows with the saves applied; the same list until either
  /// changes, so the card asks for the next page once per change.
  List<Supplier> _rows(List<Supplier> source) {
    final cache = _cache;
    if (cache != null &&
        identical(cache.source, source) &&
        cache.overlay == _overlay) {
      return cache.rows;
    }
    final ids = {for (final s in source) s.id};
    final rows = List<Supplier>.unmodifiable([
      for (final s in _added)
        if (!ids.contains(s.id) && !_gone.contains(s.id)) s,
      for (final s in source)
        if (!_gone.contains(s.id)) _edited[s.id] ?? s,
    ]);
    _cache = (source: source, overlay: _overlay, rows: rows);
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(activeBusinessIdProvider, (previous, next) {
      if (previous == next) return;
      _changeOverlay(() {
        _added.clear();
        _edited.clear();
        _leaving.clear();
      });
    });
    ref.listen(suppliersListProvider, (previous, next) {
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
    final state = ref.watch(suppliersListProvider);
    final notifier = ref.read(suppliersListProvider.notifier);
    final canCreate =
        ref.watch(allowsProvider(InventoryGates.supplierCreate)) == true;

    return PushedScaffold.slivers(
      title: l10n.suppliersTitle,
      backLabel: l10n.backTo(l10n.purchasesTitle),
      // The search box has 2 pt of slop above and below it, so the drawn
      // field sits 14 pt from the title and the card.
      spacing: 14 - UmoSearchField.hitSlop,
      onRefresh: notifier.refresh,
      actions: [
        if (canCreate)
          UmoCircleButton.compact(
            icon: Symbols.add_rounded,
            label: l10n.supplierFormAdd,
            onTap: _newSupplier,
          ),
      ],
      slivers: [
        SliverToBoxAdapter(
          child: UmoSearchField(
            placeholder: l10n.suppliersSearch,
            controller: _search,
            onQuery: notifier.search,
          ),
        ),
        SliverMainAxisGroup(slivers: _body(state, canCreate: canCreate)),
      ],
    );
  }

  List<Widget> _body(
    PagedState<Supplier, String> state, {
    required bool canCreate,
  }) {
    if (!state.allowed) return const [SliverToBoxAdapter(child: SizedBox())];
    final l10n = context.l10n;
    final notifier = ref.read(suppliersListProvider.notifier);
    void retry() => unawaited(notifier.refresh());

    if (state.showSkeleton) {
      return [
        SliverToBoxAdapter(
          child: ListSkeleton(
            label: l10n.suppliersLoadingA11y,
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
            child: ErrorStateView(
              error: state.error!,
              onRetry: retry,
              offlineBody: l10n.suppliersOfflineBody,
              errorTitle: l10n.suppliersErrorTitle,
            ),
          ),
        ),
      ];
    }

    final page = state.page!;
    if (!state.dimmed) _shownQuery = state.query;
    final rows = _rows(page.items);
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
                      icon: Symbols.local_shipping_rounded,
                      title: l10n.suppliersEmptyTitle,
                      body: l10n.suppliersEmptyBody,
                      actionLabel: canCreate ? l10n.supplierFormAdd : null,
                      onAction: canCreate ? _newSupplier : null,
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.only(top: 32),
                    child: _FadeIn(
                      key: ValueKey(('no-match', query)),
                      // Clear search sits 10 pt under the title, as drawn.
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 10,
                        children: [
                          StateCard(
                            variant: StateCardVariant.list,
                            bare: true,
                            liveRegion: true,
                            icon: Symbols.search_off_rounded,
                            title: l10n.suppliersNoMatch(query),
                          ),
                          UmoButton.emptyAction(
                            label: l10n.clearSearch,
                            onPressed: _clearSearch,
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      );
      return slivers;
    }

    slivers.add(
      PagedCardSliver<Supplier>(
        // A new business replays the rows' fade-in.
        key: ValueKey(businessId),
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
        itemBuilder: (context, supplier, _) => SupplierRow(
          key: ValueKey(supplier.id),
          supplier: supplier,
          onTap: () => _openSupplier(supplier),
          leaving: _leaving.contains(supplier.id),
          onLeft: () => _left(supplier.id),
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
