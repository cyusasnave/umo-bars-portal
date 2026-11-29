import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/placeholder_screens.dart';
import 'package:umo_bars_portal/core/widgets/tab_shell.dart';

part 'app_router.g.dart';

abstract final class Routes {
  static const home = '/home';
  static const inventory = '/inventory';
  static const orders = '/inventory/orders';
  static const finance = '/finance';
  static const admin = '/admin';
  static const reports = '/reports';

  static const staffHome = '/staff/home';
  static const staffCustomers = '/staff/customers';
  static const staffPlans = '/staff/plans';
  static const staffApps = '/staff/apps';
  static const staffResources = '/staff/resources';
}

List<UmoTab> _businessTabs(BuildContext context) {
  final l10n = context.l10n;
  return [
    UmoTab(icon: Symbols.home_rounded, label: l10n.tabHome),
    UmoTab(icon: Symbols.inventory_2_rounded, label: l10n.tabInventory),
    UmoTab(icon: Symbols.account_balance_wallet_rounded, label: l10n.tabFinance),
    UmoTab(icon: Symbols.shield_person_rounded, label: l10n.tabAdmin),
    UmoTab(icon: Symbols.bar_chart_rounded, label: l10n.tabReports),
  ];
}

List<UmoTab> _staffTabs(BuildContext context) {
  final l10n = context.l10n;
  return [
    UmoTab(icon: Symbols.home_rounded, label: l10n.tabHome),
    UmoTab(icon: Symbols.group_rounded, label: l10n.tabCustomers),
    UmoTab(icon: Symbols.workspace_premium_rounded, label: l10n.tabPlans),
    UmoTab(icon: Symbols.apps_rounded, label: l10n.tabApps),
    UmoTab(icon: Symbols.tune_rounded, label: l10n.tabResources),
  ];
}

StatefulShellBranch _branch(String path, Widget Function(BuildContext) root, {List<RouteBase> routes = const []}) =>
    StatefulShellBranch(
      routes: [GoRoute(path: path, builder: (context, _) => root(context), routes: routes)],
    );

/// M0: both shells with placeholder roots. M1 adds the auth routes and the
/// guards (signed out, no business, staff).
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: Routes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            UmoTabShell(navigationShell: shell, tabs: _businessTabs(context)),
        branches: [
          _branch(Routes.home, (c) => PlaceholderTabRoot(title: c.l10n.tabHome)),
          _branch(
            Routes.inventory,
            (c) => const PlaceholderInventoryRoot(),
            routes: [
              GoRoute(path: 'orders', builder: (_, _) => const PlaceholderPushed(title: 'Orders')),
            ],
          ),
          _branch(Routes.finance, (c) => PlaceholderTabRoot(title: c.l10n.tabFinance)),
          _branch(Routes.admin, (c) => PlaceholderTabRoot(title: c.l10n.titleAdministration)),
          _branch(Routes.reports, (c) => PlaceholderTabRoot(title: c.l10n.tabReports)),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            UmoTabShell(navigationShell: shell, tabs: _staffTabs(context)),
        branches: [
          _branch(Routes.staffHome, (c) => PlaceholderTabRoot(title: c.l10n.tabHome)),
          _branch(Routes.staffCustomers, (c) => PlaceholderTabRoot(title: c.l10n.tabCustomers)),
          _branch(Routes.staffPlans, (c) => PlaceholderTabRoot(title: c.l10n.tabPlans)),
          _branch(Routes.staffApps, (c) => PlaceholderTabRoot(title: c.l10n.tabApps)),
          _branch(Routes.staffResources, (c) => PlaceholderTabRoot(title: c.l10n.tabResources)),
        ],
      ),
    ],
  );
}
