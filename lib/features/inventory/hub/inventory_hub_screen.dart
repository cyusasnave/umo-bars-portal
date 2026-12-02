import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/permissions/permissions_providers.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/features/orders/application/open_tabs.dart';

/// The Inventory tab root (`Routes.inventory`, Canvas 4 Main): navigation
/// only. Four create shortcuts with the + badge (each behind READ and CREATE
/// on its alias, opening its full-screen form over the tab bar) and one flat
/// card of the eight lists, each shown with READ on its portal alias as the
/// MENU tree says (so rows never pop in one by one); Orders carries "N open".
/// A row opens once the router's scopes grant it, so a tap while they load
/// waits instead of bouncing. No figures, no loading or error state; "No
/// inventory access" when nothing is readable.
class InventoryHubScreen extends ConsumerStatefulWidget {
  const InventoryHubScreen({super.key});

  @override
  ConsumerState<InventoryHubScreen> createState() => _InventoryHubScreenState();
}

class _InventoryHubScreenState extends ConsumerState<InventoryHubScreen> {
  static final _aliases = {
    OrdersGates.orders.route,
    InventoryGates.productsRoute,
    InventoryGates.purchasesRoute,
    InventoryGates.supplierReturnsRoute,
    for (final kind in MovementRoute.values) kind.path,
  };

  bool _opening = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _retryFailedScopes();
    });
  }

  /// Hidden shortcuts and unreachable rows whose scopes failed ask again.
  void _retryFailedScopes() {
    for (final alias in _aliases) {
      final scopes = routeScopesProvider(alias);
      if (ref.exists(scopes) && ref.read(scopes).hasError) {
        ref.invalidate(scopes);
      }
    }
  }

  bool _granted(Gate gate) => gate == OrdersGates.orders
      ? ref.read(ordersAccessProvider).orders
      : ref.read(inventoryAccessProvider).allows(gate);

  /// Opens a list once the router lets [gate] through, so it never
  /// redirects back here.
  Future<void> _open(Gate gate, String location, {bool push = false}) async {
    if (_opening) return;
    if (!_granted(gate)) {
      _opening = true;
      try {
        _retryFailedScopes();
        await ref.read(routeScopesProvider(gate.route).future);
      } catch (error) {
        if (mounted) {
          final l10n = context.l10n;
          showUmoToast(
            context,
            isOfflineError(error)
                ? l10n.listRefreshOfflineLead
                : l10n.listRefreshFailedLead,
            error: true,
          );
        }
        return;
      } finally {
        _opening = false;
      }
      if (!mounted || !_granted(gate)) return;
    }
    if (push) {
      unawaited(context.push(location));
    } else {
      context.go(location);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    bool? reads(String alias) => ref.watch(menuCanReadProvider(alias));
    bool can(CreateGates gates) =>
        ref.watch(allowsCreateProvider(gates)) == true;
    void push(String location, {Object? extra}) =>
        unawaited(context.push(location, extra: extra));

    final actions = [
      if (can(InventoryGates.newProduct))
        QuickAction(
          icon: Symbols.inventory_2_rounded,
          first: l10n.invNewProductFirst,
          second: l10n.invNewProductSecond,
          semanticLabel: l10n.invNewProductA11y,
          adds: true,
          onTap: () => unawaited(
            context.push(Routes.productNew, extra: l10n.tabInventory),
          ),
        ),
      if (can(InventoryGates.newPurchase))
        QuickAction(
          icon: Symbols.shopping_cart_rounded,
          first: l10n.homeQuickNewPurchaseFirst,
          second: l10n.homeQuickNewPurchaseSecond,
          semanticLabel: l10n.homeQuickNewPurchaseA11y,
          adds: true,
          onTap: () => push(Routes.purchaseNew),
        ),
      if (can(InventoryGates.newStockAdjustment))
        QuickAction(
          icon: Symbols.fact_check_rounded,
          first: l10n.invNewAdjustmentFirst,
          second: l10n.invNewAdjustmentSecond,
          semanticLabel: l10n.invNewAdjustmentA11y,
          adds: true,
          onTap: () => push(
            Routes.movementNew(MovementRoute.stockAdjustments),
            extra: l10n.tabInventory,
          ),
        ),
      if (can(InventoryGates.newDamage))
        QuickAction(
          icon: Symbols.heart_broken_rounded,
          first: l10n.invRecordDamageFirst,
          second: l10n.invRecordDamageSecond,
          semanticLabel: l10n.invRecordDamageA11y,
          adds: true,
          onTap: () => push(
            Routes.movementNew(MovementRoute.damages),
            extra: l10n.tabInventory,
          ),
        ),
    ];

    final ordersReadable = reads(OrdersGates.orders.route);
    final open = ordersReadable == true
        ? ref.watch(openTabsBadgeProvider)
        : null;
    final rows = <(bool?, HubItem)>[
      (
        ordersReadable,
        HubItem(
          icon: Symbols.receipt_long_rounded,
          title: l10n.ordersTitle,
          note: open == null ? null : l10n.ordersOpenCount(open),
          onTap: () => unawaited(_open(OrdersGates.orders, Routes.orders)),
        ),
      ),
      (
        reads(InventoryGates.productsRoute),
        HubItem(
          icon: Symbols.inventory_2_rounded,
          title: l10n.productsTitle,
          onTap: () =>
              unawaited(_open(InventoryGates.products, Routes.products)),
        ),
      ),
      (
        reads(InventoryGates.purchasesRoute),
        HubItem(
          icon: Symbols.shopping_cart_rounded,
          title: l10n.purchasesTitle,
          onTap: () =>
              unawaited(_open(InventoryGates.purchases, Routes.purchases)),
        ),
      ),
      (
        reads(InventoryGates.supplierReturnsRoute),
        HubItem(
          icon: Symbols.assignment_return_rounded,
          title: l10n.returnsTitle,
          onTap: () => unawaited(
            _open(
              InventoryGates.supplierReturns,
              Routes.supplierReturns,
              push: true,
            ),
          ),
        ),
      ),
      for (final (kind, icon, title) in [
        (
          MovementRoute.stockAdjustments,
          Symbols.fact_check_rounded,
          l10n.movTitleCount,
        ),
        (
          MovementRoute.damages,
          Symbols.heart_broken_rounded,
          l10n.movTitleDamage,
        ),
        (MovementRoute.losses, Symbols.report_rounded, l10n.movTitleLoss),
        (MovementRoute.samples, Symbols.redeem_rounded, l10n.movTitleSample),
      ])
        (
          reads(kind.path),
          HubItem(
            icon: icon,
            title: title,
            onTap: () => unawaited(
              _open(kind.gates.read, Routes.movements(kind), push: true),
            ),
          ),
        ),
    ];
    final items = [
      for (final (readable, item) in rows)
        if (readable == true) item,
    ];
    // Nothing readable once the menu has answered for every row (no
    // flash of the card while it loads).
    final noAccess =
        items.isEmpty &&
        actions.isEmpty &&
        rows.every((row) => row.$1 == false);

    return TabRootScaffold(
      title: l10n.tabInventory,
      children: [
        if (actions.isNotEmpty)
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.homeQuickActionsA11y,
            child: QuickActionsRow(actions: actions),
          ),
        if (items.isNotEmpty) ...[
          if (actions.isNotEmpty) const SizedBox(height: 32),
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.tabInventory,
            child: HubList(items: items),
          ),
        ],
        if (noAccess)
          StateCard(
            variant: StateCardVariant.compact,
            icon: Symbols.inventory_2_rounded,
            title: l10n.invNoAccessTitle,
            body: l10n.invNoAccessBody,
          ),
      ],
    );
  }
}
