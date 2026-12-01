import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_picker_sheet.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/text_tabs.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/features/orders/application/open_tabs.dart';
import 'package:umo_bars_portal/features/orders/application/orders_export.dart';
import 'package:umo_bars_portal/features/orders/application/orders_lists.dart';
import 'package:umo_bars_portal/features/orders/application/orders_period.dart';
import 'package:umo_bars_portal/features/orders/application/sales_filters.dart';
import 'package:umo_bars_portal/features/orders/data/orders_models.dart';
import 'package:umo_bars_portal/features/orders/presentation/details/order_details_sheet.dart';
import 'package:umo_bars_portal/features/orders/presentation/sheets/sales_filter_sheet.dart';
import 'package:umo_bars_portal/features/orders/presentation/widgets/order_rows.dart';
import 'package:umo_bars_portal/features/orders/presentation/widgets/orders_header.dart';
import 'package:umo_bars_portal/features/orders/presentation/widgets/orders_states.dart';

/// Orders (`/inventory/orders?tab=open|paid|closed`), a drill-down of the
/// Inventory tab: back to Inventory, the Clients button, the Open · Paid ·
/// Closed lists with one period and one search, Closed's filters, Export,
/// and each list's skeleton, empty, offline, error and refresh states.
///
/// A tab tap goes to the same route with its `tab`, so a later
/// `context.go(Routes.orders)` (Home's Open tabs) lands on Open again. Each
/// tab keeps its rows while Orders is open; tab, period, search, filters
/// and scroll stay while a sale or Clients is pushed over it.
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key, this.tab});

  /// The `tab` query value as sent: `open` (also when null or unknown),
  /// `paid` or `closed`.
  final String? tab;

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  late OrdersTab _tab = OrdersTab.parse(widget.tab);
  late final TextEditingController _search = TextEditingController(
    text: ref.read(ordersSearchProvider),
  );
  final _kept = <OrdersTab>{};

  /// The query of the rows on screen per tab: while a new query loads the
  /// old rows stay dimmed, and their empty card and seeds follow them.
  final _shown = <OrdersTab, OrdersQuery>{};

  @override
  void initState() {
    super.initState();
    _keep(_tab);
  }

  @override
  void didUpdateWidget(OrdersScreen old) {
    super.didUpdateWidget(old);
    if (old.tab != widget.tab) {
      _tab = OrdersTab.parse(widget.tab);
      _keep(_tab);
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// The list providers drop their rows when nothing listens: a tab shown
  /// once stays loaded until Orders closes.
  void _keep(OrdersTab tab) {
    if (!_kept.add(tab)) return;
    switch (tab) {
      case OrdersTab.open:
        ref.listenManual(openOrdersProvider, (_, _) {});
      case OrdersTab.paid:
        ref.listenManual(paidOrdersProvider, (_, _) {});
      case OrdersTab.closed:
        ref.listenManual(closedSalesProvider, (_, _) {});
    }
  }

  void _selectTab(OrdersTab tab) {
    if (tab == _tab) return;
    setState(() => _tab = tab);
    _keep(tab);
    context.go(Routes.ordersOn(tab.name));
  }

  Future<void> _refresh() {
    ref.invalidate(openTabsCountProvider);
    return switch (_tab) {
      OrdersTab.open => ref.read(openOrdersProvider.notifier).refresh(),
      OrdersTab.paid => ref.read(paidOrdersProvider.notifier).refresh(),
      OrdersTab.closed => ref.read(closedSalesProvider.notifier).refresh(),
    };
  }

  /// Closes on a business switch, and a pick made from the old business's
  /// T is dropped.
  Future<void> _pickPeriod() async {
    final today = ref.read(businessDateProvider);
    if (today == null) return;
    final businessId = ref.read(activeBusinessIdProvider);
    final navigator = Navigator.of(context, rootNavigator: true);
    final current = ref.read(ordersPeriodProvider);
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
      );
    } finally {
      open = false;
      switched.close();
    }
    if (!mounted || picked == null || picked == current) return;
    if (ref.read(activeBusinessIdProvider) != businessId) return;
    _selectPeriod(picked);
  }

  void _tryLast7Days() {
    final today = ref.read(businessDateProvider);
    if (today == null) return;
    _selectPeriod(Period.preset(PeriodPreset.last7Days, today));
  }

  /// Every tab reloads from page 1 (rows dimmed) and the list goes back to
  /// the top.
  void _selectPeriod(Period period) {
    ref.read(ordersPeriodProvider.notifier).select(period);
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

  void _onSearch(String query) =>
      ref.read(ordersSearchProvider.notifier).set(query);

  Future<void> _openFilters() async {
    final closed = ref.read(closedSalesProvider);
    final result = await showSalesFilterSheet(
      context,
      applied: ref.read(salesFiltersProvider),
      appliedCount: closed.dimmed || closed.page == null ? null : closed.total,
    );
    if (!mounted || result == null) return;
    ref.read(salesFiltersProvider.notifier).apply(result);
  }

  void _openSale(Sale sale, OrdersQuery shown) {
    // A category filter trims each sale to that category: the sale screen
    // then waits for the whole sale instead of drawing the row.
    final trimmed = shown.filters.applied.contains(SalesFilterField.category);
    unawaited(
      context.push(Routes.orderSale(sale.id), extra: trimmed ? null : sale),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final period = ref.watch(ordersPeriodProvider);
    final filters = ref.watch(salesFiltersProvider);
    final canExport = ref.watch(allowsProvider(OrdersGates.export)) == true;
    final canClients = ref.watch(allowsProvider(OrdersGates.clients)) == true;
    if (_tab == OrdersTab.closed) {
      // The filter options load while Closed shows, so the sheet opens at
      // its full height instead of growing under the finger.
      ref.listen(sellersProvider, (_, _) {});
      ref.listen(paymentModesProvider, (_, _) {});
      ref.listen(productCategoriesProvider, (_, _) {});
    }

    final ({List<Widget> slivers, bool hasRows}) body = switch (_tab) {
      OrdersTab.open => _tabBody(
        OrdersTab.open,
        ref.watch(openOrdersProvider),
        ref.read(openOrdersProvider.notifier),
        (context, draft, shown, today, currency) => OpenOrderRow(
          draft: draft,
          today: today,
          currency: currency,
          onTap: () => unawaited(showOrderDetailsSheet(context, draft: draft)),
        ),
      ),
      OrdersTab.paid => _tabBody(
        OrdersTab.paid,
        ref.watch(paidOrdersProvider),
        ref.read(paidOrdersProvider.notifier),
        (context, draft, shown, today, currency) => PaidOrderRow(
          draft: draft,
          today: today,
          currency: currency,
          onTap: () => unawaited(showOrderDetailsSheet(context, draft: draft)),
        ),
      ),
      OrdersTab.closed => _tabBody(
        OrdersTab.closed,
        ref.watch(closedSalesProvider),
        ref.read(closedSalesProvider.notifier),
        (context, sale, shown, today, currency) => ClosedSaleRow(
          sale: sale,
          today: today,
          currency: currency,
          onTap: sale.id.isEmpty ? null : () => _openSale(sale, shown),
        ),
      ),
    };

    final rtl = Directionality.of(context) == TextDirection.rtl;
    return TabRootScaffold.slivers(
      title: l10n.ordersTitle,
      // The tabs' 48 pt box starts 2 pt above their drawing at y 110.
      contentTop: 56 - UmoTextTabs.hitSlop,
      // The board's back circle sits 16 pt from the edge, as on pushed
      // screens.
      leading: Transform.translate(
        offset: Offset(rtl ? 2 : -2, 0),
        child: UmoBackButton(label: l10n.ordersBackToInventory),
      ),
      trailing: [
        if (canClients)
          UmoCircleButton(
            icon: Symbols.group_rounded,
            label: l10n.clientsTitle,
            onTap: () => unawaited(context.push(Routes.clients)),
          ),
      ],
      onRefresh: _refresh,
      header: [
        SliverToBoxAdapter(
          child: OrdersHeader(
            tab: _tab,
            onTab: _selectTab,
            period: period,
            onPeriod: () => unawaited(_pickPeriod()),
            onExport: canExport && body.hasRows
                ? (button) => unawaited(exportOrders(button, ref, _tab))
                : null,
            searchController: _search,
            onSearch: _onSearch,
            filters: filters,
            onFilter: () => unawaited(_openFilters()),
            onRemoveFilter: (field) =>
                ref.read(salesFiltersProvider.notifier).remove(field),
            onClearFilters: () =>
                ref.read(salesFiltersProvider.notifier).clear(),
          ),
        ),
      ],
      bodyKey: _tab,
      body: body.slivers,
    );
  }

  /// One tab's list under the header: the skeleton (first load, first
  /// visit, business switch), the offline or error card, or the rows
  /// (dimmed while a new query loads) with the inline notice above them
  /// after a failed refresh, or the empty card.
  ({List<Widget> slivers, bool hasRows}) _tabBody<T>(
    OrdersTab tab,
    PagedState<T, OrdersQuery> state,
    PagedController<T, OrdersQuery> notifier,
    Widget Function(
      BuildContext context,
      T item,
      OrdersQuery shown,
      DateTime? today,
      String currency,
    )
    row,
  ) {
    const none = (slivers: <Widget>[], hasRows: false);
    if (!state.allowed) return none;
    final l10n = context.l10n;
    Future<void> retry() => notifier.refresh();

    if (state.showSkeleton) {
      return (
        slivers: [
          SliverToBoxAdapter(
            child: ListSkeleton(label: l10n.ordersLoadingA11y),
          ),
        ],
        hasRows: false,
      );
    }
    if (state.showError) {
      final error = state.error!;
      return (
        slivers: [
          SliverToBoxAdapter(
            child: OrdersFadeIn(
              key: ValueKey(('error', state.offline)),
              child: OrdersErrorCard(
                error: error,
                onRetry: () => unawaited(retry()),
              ),
            ),
          ),
        ],
        hasRows: false,
      );
    }

    final page = state.page!;
    if (!state.dimmed) _shown[tab] = state.query;
    final shown = _shown[tab] ?? state.query;
    final today = ref.watch(businessDateProvider);
    final currency = ref.watch(currencyCodeProvider);
    final businessId = ref.watch(activeBusinessIdProvider);

    final slivers = <Widget>[
      if (state.refreshError != null)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: OrdersFadeIn(
              child: OrdersRefreshNotice(
                offline: state.offline,
                onRetry: () => unawaited(retry()),
              ),
            ),
          ),
        ),
    ];

    if (page.items.isEmpty) {
      slivers.add(
        SliverToBoxAdapter(
          child: DimWhileLoading(
            loading: state.dimmed,
            child: _emptyCard(tab, shown, today),
          ),
        ),
      );
      return (slivers: slivers, hasRows: false);
    }

    slivers.add(
      PagedCardSliver<T>(
        key: ValueKey(('rows', tab, businessId)),
        page: page,
        dimmed: state.dimmed,
        onLoadMore: () => unawaited(notifier.loadMore()),
        onRetry: () => unawaited(notifier.retryMore()),
        itemBuilder: (context, item, _) =>
            row(context, item, shown, today, currency),
      ),
    );
    // Dimmed rows belong to the previous query: Export, which exports the
    // new one, waits for its page 1.
    return (slivers: slivers, hasRows: !state.dimmed);
  }

  Widget _emptyCard(OrdersTab tab, OrdersQuery shown, DateTime? today) {
    final l10n = context.l10n;
    final reason = shown.search.isNotEmpty
        ? OrdersEmptyReason.search
        : tab == OrdersTab.closed && !shown.filters.isEmpty
        ? OrdersEmptyReason.filters
        : OrdersEmptyReason.tab;
    final period = shown.period;
    final f = UmoDateFormat(
      l10n,
      currentYear: today?.year ?? DateTime.now().year,
    );
    final short =
        period?.preset == PeriodPreset.today ||
        period?.preset == PeriodPreset.yesterday;
    return OrdersFadeIn(
      key: ValueKey(('empty', tab, reason, shown.search)),
      child: OrdersEmptyCard(
        tab: tab,
        reason: reason,
        search: shown.search,
        periodLabel: period?.label(f) ?? '',
        onClearSearch: _search.clear,
        onClearFilters: () => ref.read(salesFiltersProvider.notifier).clear(),
        onTryLast7Days: short && today != null ? _tryLast7Days : null,
      ),
    );
  }
}
