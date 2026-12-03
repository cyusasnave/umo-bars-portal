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
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';

/// The Finance tab root (`Routes.finance`, Canvas 5 Main): navigation only.
/// Four create shortcuts with the + badge (each behind READ and CREATE on
/// its alias): the three voucher forms over the tab bar and New account,
/// which opens Financial accounts with its add sheet. Then one flat card of
/// the four lists in the portal menu's order, each shown with READ on its
/// alias as the MENU tree says (so rows never pop in one by one). A row
/// opens once the router's scopes grant it. No figures, no loading or error
/// state; "No finance access" when nothing is readable.
class FinanceHubScreen extends ConsumerStatefulWidget {
  const FinanceHubScreen({super.key});

  @override
  ConsumerState<FinanceHubScreen> createState() => _FinanceHubScreenState();
}

class _FinanceHubScreenState extends ConsumerState<FinanceHubScreen> {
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
    for (final alias in FinanceGates.hubRoutes) {
      final scopes = routeScopesProvider(alias);
      if (ref.exists(scopes) && ref.read(scopes).hasError) {
        ref.invalidate(scopes);
      }
    }
  }

  /// Pushes [location] once the router lets [gate] through, so it never
  /// redirects back here.
  Future<void> _open(Gate gate, String location) async {
    if (_opening) return;
    bool granted() => ref.read(financeAccessProvider).allows(gate);
    if (!granted()) {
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
      if (!mounted || !granted()) return;
    }
    unawaited(context.push(location));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    bool can(CreateGates gates) =>
        ref.watch(allowsCreateProvider(gates)) == true;
    void push(String location) => unawaited(context.push(location));

    final actions = [
      for (final (kind, first, second) in [
        (
          VoucherKind.payment,
          l10n.homeQuickPaymentMadeFirst,
          l10n.homeQuickPaymentMadeSecond,
        ),
        (
          VoucherKind.receipt,
          l10n.finQuickPaymentReceivedFirst,
          l10n.finQuickPaymentReceivedSecond,
        ),
        (
          VoucherKind.contra,
          l10n.finQuickMoneyTransferFirst,
          l10n.finQuickMoneyTransferSecond,
        ),
      ])
        if (can(kind.createGates))
          QuickAction(
            icon: kind.icon,
            first: first,
            second: second,
            semanticLabel: kind.newA11y(l10n),
            adds: true,
            onTap: () => push(Routes.voucherNew(kind)),
          ),
      if (can(FinanceGates.accountCreate))
        QuickAction(
          icon: Symbols.account_balance_rounded,
          first: l10n.finQuickNewAccountFirst,
          second: l10n.finQuickNewAccountSecond,
          semanticLabel: l10n.finNewAccountA11y,
          adds: true,
          onTap: () => push(Routes.accountsNew),
        ),
    ];

    final rows = <(bool?, HubItem)>[
      for (final kind in VoucherKind.values)
        (
          ref.watch(menuCanReadProvider(kind.route)),
          HubItem(
            icon: kind.icon,
            title: kind.listTitle(l10n),
            onTap: () =>
                unawaited(_open(kind.gates.read, Routes.vouchers(kind))),
          ),
        ),
      (
        ref.watch(menuCanReadProvider(FinanceGates.accountsRoute)),
        HubItem(
          icon: Symbols.account_balance_rounded,
          title: l10n.finFinancialAccounts,
          onTap: () => unawaited(_open(FinanceGates.accounts, Routes.accounts)),
        ),
      ),
    ];
    final items = [
      for (final (readable, item) in rows)
        if (readable == true) item,
    ];
    // Nothing readable once the menu has answered for every row (no flash
    // of the card while it loads).
    final noAccess =
        items.isEmpty &&
        actions.isEmpty &&
        rows.every((row) => row.$1 == false);

    return TabRootScaffold(
      title: l10n.tabFinance,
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
            label: l10n.tabFinance,
            child: HubList(items: items),
          ),
        ],
        if (noAccess)
          StateCard(
            variant: StateCardVariant.compact,
            icon: Symbols.account_balance_wallet_rounded,
            title: l10n.finNoAccessTitle,
            body: l10n.finNoAccessBody,
          ),
      ],
    );
  }
}
