import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/permissions/open_when_granted.dart';
import 'package:umo_bars_portal/core/permissions/permissions_providers.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';

/// The Reports tab root (`Routes.reports`, Canvas 6 Main): navigation only,
/// the portal's Reports sidebar in its order. Inventory report, Client
/// loans and Business loans in one card (no title; "Stock and loans" for
/// screen readers), then "Financial reports": Balance sheet, Income
/// statement, Cash flow statement, General ledger, Trial balance. Each row
/// shows with READ on its alias in the MENU tree (no rows popping in), a
/// group only with a row, and a row opens once the router's scopes grant
/// it. Nothing is fetched; "No reports access" when nothing is readable.
class ReportsHubScreen extends ConsumerStatefulWidget {
  const ReportsHubScreen({super.key});

  @override
  ConsumerState<ReportsHubScreen> createState() => _ReportsHubScreenState();
}

class _ReportsHubScreenState extends ConsumerState<ReportsHubScreen> {
  static const _aliases = [
    ...ReportsGates.stockAndLoansAliases,
    ...ReportsGates.financialAliases,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      retryFailedScopes(ref, _aliases);
      // A menu that failed at sign-in is asked for again once here.
      final owner = ref.read(permissionsOwnerProvider);
      if (owner != null) {
        final menu = menuTreeProvider(owner);
        if (ref.exists(menu) && ref.read(menu).hasError) ref.invalidate(menu);
      }
    });
  }

  void _open(String alias, String location) {
    final gate = ReportsGates.readOn(alias);
    if (gate == null) return;
    unawaited(
      openWhenGranted(
        context,
        ref,
        gate: gate,
        granted: () => ref.read(reportsAccessProvider).allows(gate),
        location: location,
        push: true,
        retryAliases: _aliases,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final owner = ref.watch(permissionsOwnerProvider);
    final menu = owner == null ? null : ref.watch(menuTreeProvider(owner));
    final menuFailed = menu != null && menu.hasError && !menu.isLoading;
    bool? reads(String alias) => ref.watch(menuCanReadProvider(alias));

    (bool?, HubItem) row(
      String alias,
      String location,
      IconData icon,
      String title,
    ) => (
      reads(alias),
      HubItem(icon: icon, title: title, onTap: () => _open(alias, location)),
    );

    final stockAndLoans = [
      row(
        ReportsGates.inventoryReportRoute,
        Routes.inventoryReport,
        Symbols.inventory_rounded,
        l10n.repInventoryReport,
      ),
      row(
        ReportsGates.clientLoansRoute,
        Routes.clientLoans,
        Symbols.person_rounded,
        l10n.titleClientLoans,
      ),
      row(
        ReportsGates.businessLoansRoute,
        Routes.businessLoans,
        Symbols.storefront_rounded,
        l10n.repBusinessLoans,
      ),
    ];
    final financial = [
      row(
        ReportsGates.balanceSheetRoute,
        Routes.balanceSheet,
        Symbols.account_balance_rounded,
        l10n.repBalanceSheet,
      ),
      row(
        ReportsGates.incomeStatementRoute,
        Routes.incomeStatement,
        Symbols.show_chart_rounded,
        l10n.repIncomeStatement,
      ),
      row(
        ReportsGates.cashFlowRoute,
        Routes.cashFlowStatement,
        Symbols.swap_vert_rounded,
        l10n.repCashFlow,
      ),
      row(
        ReportsGates.generalLedgerRoute,
        Routes.generalLedger,
        Symbols.menu_book_rounded,
        l10n.repGeneralLedger,
      ),
      row(
        ReportsGates.trialBalanceRoute,
        Routes.trialBalance,
        Symbols.balance_rounded,
        l10n.repTrialBalance,
      ),
    ];

    List<HubItem> shown(List<(bool?, HubItem)> rows) => [
      for (final (readable, item) in rows)
        if (readable == true) item,
    ];
    final first = shown(stockAndLoans);
    final second = shown(financial);
    // Only once the menu has said no to every row (no flash while it loads).
    final noAccess = [
      ...stockAndLoans,
      ...financial,
    ].every((row) => row.$1 == false);

    return TabRootScaffold(
      title: l10n.tabReports,
      children: [
        if (first.isNotEmpty)
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.repStockAndLoansA11y,
            child: HubList(items: first),
          ),
        if (second.isNotEmpty) ...[
          if (first.isNotEmpty) const SizedBox(height: 28),
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.repFinancialReports,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                UmoSectionTitle(l10n.repFinancialReports),
                HubList(items: second),
              ],
            ),
          ),
        ],
        if (menuFailed)
          ErrorStateView(
            error: menu.error!,
            onRetry: () => ref.invalidate(menuTreeProvider(owner!)),
          )
        else if (noAccess)
          StateCard(
            variant: StateCardVariant.compact,
            icon: Symbols.bar_chart_rounded,
            title: l10n.repNoAccessTitle,
            body: l10n.repNoAccessBody,
          ),
      ],
    );
  }
}
