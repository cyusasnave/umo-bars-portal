import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/orders/application/orders_lists.dart';

/// Why a list came back empty, in the order that wins: the search, then
/// the Closed filters, then the tab itself.
enum OrdersEmptyReason { search, filters, tab }

/// The empty card in place of the list card (Canvas 3 list empty: 44 pt
/// #A1A1AA glyph, 20/25 title, 15/20 body, a tinted action):
/// - search: "No results for “Kevin”", what that tab's search covers,
///   Clear search;
/// - filters (Closed): "No sales match these filters", the period, Clear
///   filters;
/// - the tab: "No open tabs", "No bills waiting", or "No sales yet" with
///   the period and Try last 7 days ([onTryLast7Days], only on Today or
///   Yesterday).
///
/// Announced when it appears.
class OrdersEmptyCard extends StatelessWidget {
  const OrdersEmptyCard({
    super.key,
    required this.tab,
    required this.reason,
    required this.search,
    required this.periodLabel,
    required this.onClearSearch,
    required this.onClearFilters,
    this.onTryLast7Days,
  });

  final OrdersTab tab;
  final OrdersEmptyReason reason;

  /// The trimmed search the rows were asked with.
  final String search;
  final String periodLabel;
  final VoidCallback onClearSearch;
  final VoidCallback onClearFilters;
  final VoidCallback? onTryLast7Days;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final closed = tab == OrdersTab.closed;
    return switch (reason) {
      OrdersEmptyReason.search => StateCard(
        variant: StateCardVariant.list,
        liveRegion: true,
        icon: Symbols.search_off_rounded,
        title: l10n.ordersNoResults(search),
        body: closed ? l10n.ordersSearchHintSales : l10n.ordersSearchHintTabs,
        actionLabel: l10n.clearSearch,
        onAction: onClearSearch,
      ),
      OrdersEmptyReason.filters => StateCard(
        variant: StateCardVariant.list,
        liveRegion: true,
        icon: Symbols.filter_alt_off_rounded,
        title: l10n.ordersEmptyFilteredTitle,
        body: periodLabel,
        actionLabel: l10n.clearFilters,
        onAction: onClearFilters,
      ),
      OrdersEmptyReason.tab => switch (tab) {
        OrdersTab.open => StateCard(
          variant: StateCardVariant.list,
          liveRegion: true,
          icon: Symbols.local_bar_rounded,
          title: l10n.ordersEmptyOpenTitle,
          body: l10n.ordersEmptyOpenBody,
        ),
        OrdersTab.paid => StateCard(
          variant: StateCardVariant.list,
          liveRegion: true,
          icon: Symbols.payments_rounded,
          title: l10n.ordersEmptyPaidTitle,
          body: l10n.ordersEmptyPaidBody,
        ),
        OrdersTab.closed => StateCard(
          variant: StateCardVariant.list,
          liveRegion: true,
          icon: Symbols.receipt_long_rounded,
          title: l10n.ordersEmptyClosedTitle,
          body: periodLabel,
          actionLabel: onTryLast7Days == null ? null : l10n.ordersTryLast7Days,
          onAction: onTryLast7Days,
        ),
      },
    };
  }
}

/// Page 1 failed with nothing on screen: "No internet connection" (Orders'
/// own body) only for a real connection failure, else "Couldn’t load
/// orders". Try again asks page 1 again.
class OrdersErrorCard extends StatelessWidget {
  const OrdersErrorCard({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ErrorStateView(
      error: error,
      onRetry: onRetry,
      offlineBody: l10n.ordersOfflineBody,
      errorTitle: l10n.ordersErrorTitle,
    );
  }
}

/// A refresh or a query change failed with rows on screen: they stay, and
/// this sits above the card with Try again.
class OrdersRefreshNotice extends StatelessWidget {
  const OrdersRefreshNotice({
    super.key,
    required this.offline,
    required this.onRetry,
  });

  final bool offline;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InlineNotice(
      lead: offline ? l10n.listRefreshOfflineLead : l10n.listRefreshFailedLead,
      body: l10n.listRefreshStaleBody,
      actionLabel: l10n.tryAgain,
      onAction: onRetry,
    );
  }
}

/// State cards fade in over 150 ms when they appear (Canvas 9 "Search
/// results"); at once under Reduce Motion. Key it by what it shows so a new
/// card fades in again.
class OrdersFadeIn extends StatelessWidget {
  const OrdersFadeIn({super.key, required this.child});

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
