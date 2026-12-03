import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/session_period.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/summary_figures.dart';
import 'package:umo_bars_portal/features/reports/lists/application/report_lists.dart';
import 'package:umo_bars_portal/features/reports/lists/presentation/client_loan_row.dart';
import 'package:umo_bars_portal/features/reports/lists/presentation/report_filter_sheets.dart';
import 'package:umo_bars_portal/features/reports/lists/presentation/report_list_exports.dart';
import 'package:umo_bars_portal/features/reports/lists/presentation/report_list_screen.dart';
import 'package:umo_bars_portal/features/reports/shared/data/client_loans_data.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_list_frame.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_period.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_states.dart';

/// Client loans (`Routes.clientLoans`, Canvas 6 ClientLoans), pushed in the
/// Reports tab with the tab bar kept; Home opens it too (back goes to the
/// hub). The period with Export, "Search clients" and Filter by server
/// (chip "Server: …"), then one card with Total loan balance (the server's
/// metadata) over the "Charged loans" row, then each client with their
/// open loans (two, then "+N more" / "Show less"), and the count. A charge
/// or a revert elsewhere reloads it.
class ClientLoansScreen extends ConsumerStatefulWidget {
  const ClientLoansScreen({super.key});

  @override
  ConsumerState<ClientLoansScreen> createState() => _ClientLoansScreenState();
}

class _ClientLoansScreenState extends ConsumerState<ClientLoansScreen>
    with ReportSearchHolder {
  /// Clients whose every loan is shown; cleared when page 1 loads again,
  /// kept while paging.
  final _expanded = <String>{};

  ClientLoansController get _controller =>
      ref.read(clientLoansProvider.notifier);

  void _setFilter(String? server) {
    _controller.setFilter(server);
    scrollReportToTop(context);
  }

  void _clearSearchAndFilter() {
    reportSearch.clear();
    _controller.clearSearchAndFilter();
    scrollReportToTop(context);
  }

  Future<void> _filter() async {
    final state = ref.read(clientLoansProvider);
    final picked = await pickReportServer(
      context,
      ref,
      controller: _controller,
      applied: state.query.filter,
      appliedCount: appliedCount(state),
    );
    if (picked == null || !mounted) return;
    _setFilter(picked.value);
  }

  void _toggle(String clientId) => setState(() {
    if (!_expanded.remove(clientId)) _expanded.add(clientId);
  });

  @override
  Widget build(BuildContext context) {
    listenBusinessSwitch();
    ref.listen(clientLoansProvider, (previous, next) {
      final landed =
          previous != null &&
          previous.loading &&
          !next.loading &&
          next.error == null;
      if (landed && _expanded.isNotEmpty) setState(_expanded.clear);
    });
    final l10n = context.l10n;
    final state = ref.watch(clientLoansProvider);
    final controller = _controller;
    final dates = watchDates();
    final currency = ref.watch(currencyCodeProvider);
    final canExport =
        ref.watch(allowsProvider(ReportsGates.clientLoansExport)) == true;
    final applied = state.query.filter;

    return ReportListFrame<ClientLoans, ReportQuery<String>>(
      title: l10n.titleClientLoans,
      backLabel: l10n.backTo(l10n.tabReports),
      state: state,
      period: ReportPeriodButton(
        scope: ReportPeriods.clientLoans,
        onChanged: (_) => scrollReportToTop(context),
      ),
      loadingLabel: l10n.repLoadingClientLoansA11y,
      search: ReportSearch(
        controller: reportSearch,
        placeholder: l10n.repSearchClients,
        onQuery: controller.setSearch,
      ),
      filterCount: applied == null ? 0 : 1,
      onFilter: () => unawaited(_filter()),
      filters: [
        if (applied != null)
          AppliedFilter(
            label: l10n.repChipServer(applied),
            onRemove: () => _setFilter(null),
          ),
      ],
      canExport: canExport,
      exportLabel: l10n.repExportClientLoans,
      onExport: (button) => unawaited(
        exportClientLoans(
          button,
          ref,
          controller: controller,
          query: state.query,
          total: state.total ?? 0,
          currentYear: dates.currentYear,
        ),
      ),
      onRefresh: controller.refresh,
      onLoadMore: () => unawaited(controller.loadMore()),
      onRetryMore: () => unawaited(controller.retryMore()),
      countText: l10n.repCountClients,
      persistentSummary: (context, state) => _summary(context, state, currency),
      itemBuilder: (context, client, _) => ClientLoanRow(
        key: ValueKey(client.clientId),
        client: client,
        dates: dates,
        currency: currency,
        expanded: _expanded.contains(client.clientId),
        onToggle: () => _toggle(client.clientId),
      ),
      emptyBuilder: (context, shown) => _empty(shown),
    );
  }

  /// The card in every state, so Charged loans (its own endpoint) stays
  /// reachable: the figure shows once page 1 is in (critic 39); the
  /// "Charged loans" row is always there.
  Widget _summary(
    BuildContext context,
    PagedState<ClientLoans, ReportQuery<String>> state,
    String currency,
  ) => _Summary(
    showFigure: state.page != null,
    total: state.page == null
        ? null
        : formatMoney(
            state.metadata.metaNumber('totalLoanBalance') ?? 0,
            currency: currency,
          ),
    onCharged: () => unawaited(context.push(Routes.chargedLoans())),
  );

  /// A search or a server: the board's "No client loans match" with "Clear
  /// search and filter"; an empty period: "No client loans in this period"
  /// with "Show all time"; nothing at all: "No client loans".
  Widget _empty(ReportQuery<String> shown) {
    final l10n = context.l10n;
    if (shown.search.isNotEmpty || shown.filter != null) {
      return ReportStateCard(
        icon: Symbols.search_off_rounded,
        title: l10n.repNoClientLoansMatch,
        linkLabel: l10n.repClearSearchAndFilter,
        onLink: _clearSearchAndFilter,
      );
    }
    if (!shown.isAllTime) {
      return ReportStateCard(
        icon: Symbols.person_rounded,
        title: l10n.repNoClientLoansPeriod,
        body: l10n.repTryLongerPeriod,
        linkLabel: l10n.repShowAllTime,
        onLink: () => showAllTime(ReportPeriods.clientLoans),
      );
    }
    return ReportStateCard(
      icon: Symbols.person_rounded,
      title: l10n.repNoClientLoans,
    );
  }
}

/// The summary card: "Total loan balance" (padding 16 16 14 16) over the
/// "Charged loans" row (hub row look, a hairline above), which opens
/// Charged loans. A null [total] draws the figure's skeleton; without
/// [showFigure] only the row is left.
class _Summary extends StatelessWidget {
  const _Summary({
    required this.total,
    required this.onCharged,
    this.showFigure = true,
  });

  final String? total;
  final bool showFigure;
  final VoidCallback onCharged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UmoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showFigure) ...[
            SummaryFigure.single(label: l10n.repTotalLoanBalance, value: total),
            const Divider(height: 1, thickness: 1, color: UmoColors.hairline),
          ],
          HubRow(
            item: HubItem(
              icon: Symbols.badge_rounded,
              title: l10n.repChargedLoans,
              onTap: onCharged,
            ),
          ),
        ],
      ),
    );
  }
}
