import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/utils/session_period.dart';
import 'package:umo_bars_portal/core/widgets/summary_figures.dart';
import 'package:umo_bars_portal/features/reports/lists/application/report_lists.dart';
import 'package:umo_bars_portal/features/reports/lists/data/business_loans_data.dart';
import 'package:umo_bars_portal/features/reports/lists/data/inventory_report_data.dart';
import 'package:umo_bars_portal/features/reports/lists/presentation/report_filter_sheets.dart';
import 'package:umo_bars_portal/features/reports/lists/presentation/report_list_exports.dart';
import 'package:umo_bars_portal/features/reports/lists/presentation/report_rows.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_list_frame.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_period.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_states.dart';

/// Which plain report list a [ReportListScreen] shows.
enum ReportListKind {
  /// `Routes.inventoryReport`: GET /core/report/inventory.
  inventory,

  /// `Routes.businessLoans`: GET /core/report/accounts-payable.
  business,
}

/// Inventory report or Business loans (Canvas 6 ReportList), pushed in the
/// Reports tab with the tab bar kept: "Back to Reports", the large title,
/// the period (All time first, kept for the session) with Export at the
/// right (EXPORT and rows only), the search and the one filter (a product /
/// a year, chip "Product: …" / "Year: 2026"), then Business loans' Total
/// loan balance, the rows (no taps) and the count under them.
class ReportListScreen extends StatelessWidget {
  const ReportListScreen({super.key, required this.kind});

  final ReportListKind kind;

  @override
  Widget build(BuildContext context) => switch (kind) {
    ReportListKind.inventory => const _InventoryReportView(),
    ReportListKind.business => const _BusinessLoansView(),
  };
}

/// What the two lists (and Client loans) share: the search field the empty
/// card can clear, cleared too on a business switch (the controller drops
/// the search and the filter then).
mixin ReportSearchHolder<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  final reportSearch = TextEditingController();

  /// The last non-null business: an in-app switch goes A → null → B.
  String? _business;

  @override
  void dispose() {
    reportSearch.dispose();
    super.dispose();
  }

  /// Call first in build.
  void listenBusinessSwitch() {
    ref.listen(activeBusinessIdProvider, (previous, next) {
      _business ??= previous;
      if (next == null) return;
      if (_business != null && next != _business) reportSearch.clear();
      _business = next;
    });
  }

  /// The empty card's "Show all time".
  void showAllTime(PeriodScope scope) {
    final today = ref.read(businessDateProvider);
    if (today == null) return;
    ref
        .read(screenPeriodProvider(scope).notifier)
        .select(Period.preset(PeriodPreset.allTime, today));
    scrollReportToTop(context);
  }

  UmoDateFormat watchDates() {
    final today = ref.watch(businessDateProvider);
    return UmoDateFormat(
      context.l10n,
      currentYear: today?.year ?? DateTime.now().year,
    );
  }

  /// The list's own total for the applied filter (the sheet opens on it).
  int? appliedCount(PagedState<Object?, Object?> state) =>
      state.page == null || state.dimmed ? null : state.total;
}

class _InventoryReportView extends ConsumerStatefulWidget {
  const _InventoryReportView();

  @override
  ConsumerState<_InventoryReportView> createState() =>
      _InventoryReportViewState();
}

class _InventoryReportViewState extends ConsumerState<_InventoryReportView>
    with ReportSearchHolder {
  InventoryReportController get _controller =>
      ref.read(inventoryReportProvider.notifier);

  void _setFilter(String? product) {
    _controller.setFilter(product);
    scrollReportToTop(context);
  }

  Future<void> _filter() async {
    final state = ref.read(inventoryReportProvider);
    final picked = await pickReportProduct(
      context,
      ref,
      controller: _controller,
      applied: state.query.filter,
      appliedCount: appliedCount(state),
    );
    if (picked == null || !mounted) return;
    _setFilter(picked.value);
  }

  @override
  Widget build(BuildContext context) {
    listenBusinessSwitch();
    final l10n = context.l10n;
    final state = ref.watch(inventoryReportProvider);
    final controller = _controller;
    final dates = watchDates();
    final canExport =
        ref.watch(allowsProvider(ReportsGates.inventoryReportExport)) == true;
    final applied = state.query.filter;

    return ReportListFrame<InventoryMovement, ReportQuery<String>>(
      title: l10n.repInventoryReport,
      backLabel: l10n.backTo(l10n.tabReports),
      state: state,
      period: ReportPeriodButton(
        scope: ReportPeriods.inventory,
        onChanged: (_) => scrollReportToTop(context),
      ),
      loadingLabel: l10n.repLoadingInventoryA11y,
      search: ReportSearch(
        controller: reportSearch,
        placeholder: l10n.pickerSearchProducts,
        onQuery: controller.setSearch,
      ),
      filterCount: applied == null ? 0 : 1,
      onFilter: () => unawaited(_filter()),
      filters: [
        if (applied != null)
          AppliedFilter(
            label: l10n.repChipProduct(applied),
            onRemove: () => _setFilter(null),
          ),
      ],
      canExport: canExport,
      exportLabel: l10n.repExportInventory,
      onExport: (button) => unawaited(
        exportInventoryReport(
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
      countText: l10n.repCountMovements,
      itemBuilder: (context, movement, _) => InventoryMovementRow(
        key: ValueKey(movement.id),
        movement: movement,
        dates: dates,
      ),
      emptyBuilder: (context, shown) => ReportEmptyCard(
        icon: Symbols.inventory_rounded,
        emptyTitle: l10n.repNoMovementsYet,
        search: shown.search,
        filtered: shown.filter != null,
        allTime: shown.isAllTime,
        onClearSearch: reportSearch.clear,
        onClearFilters: () => _setFilter(null),
        onShowAll: () => showAllTime(ReportPeriods.inventory),
      ),
    );
  }
}

class _BusinessLoansView extends ConsumerStatefulWidget {
  const _BusinessLoansView();

  @override
  ConsumerState<_BusinessLoansView> createState() => _BusinessLoansViewState();
}

class _BusinessLoansViewState extends ConsumerState<_BusinessLoansView>
    with ReportSearchHolder {
  BusinessLoansController get _controller =>
      ref.read(businessLoansProvider.notifier);

  void _setFilter(int? year) {
    _controller.setFilter(year);
    scrollReportToTop(context);
  }

  Future<void> _filter() async {
    final state = ref.read(businessLoansProvider);
    final picked = await pickReportYear(
      context,
      ref,
      controller: _controller,
      applied: state.query.filter,
      appliedCount: appliedCount(state),
    );
    if (picked == null || !mounted) return;
    _setFilter(picked.value);
  }

  @override
  Widget build(BuildContext context) {
    listenBusinessSwitch();
    final l10n = context.l10n;
    final state = ref.watch(businessLoansProvider);
    final controller = _controller;
    final dates = watchDates();
    final currency = ref.watch(currencyCodeProvider);
    final canExport =
        ref.watch(allowsProvider(ReportsGates.businessLoansExport)) == true;
    final applied = state.query.filter;

    return ReportListFrame<BusinessLoan, ReportQuery<int>>(
      title: l10n.repBusinessLoans,
      backLabel: l10n.backTo(l10n.tabReports),
      state: state,
      period: ReportPeriodButton(
        scope: ReportPeriods.businessLoans,
        onChanged: (_) => scrollReportToTop(context),
      ),
      loadingLabel: l10n.repLoadingBusinessLoansA11y,
      search: ReportSearch(
        controller: reportSearch,
        placeholder: l10n.repSearchLedgers,
        onQuery: controller.setSearch,
      ),
      filterCount: applied == null ? 0 : 1,
      onFilter: () => unawaited(_filter()),
      filters: [
        if (applied != null)
          AppliedFilter(
            label: l10n.repChipYear('$applied'),
            onRemove: () => _setFilter(null),
          ),
      ],
      canExport: canExport,
      exportLabel: l10n.repExportBusinessLoans,
      onExport: (button) => unawaited(
        exportBusinessLoans(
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
      countText: l10n.repCountLedgers,
      // The server's figure (RWF 0 when nothing matches), also over the
      // empty card; hidden while page 1 loads or failed.
      summary: (context, state) => SummaryFigures(
        figures: [
          (
            label: l10n.repTotalLoanBalance,
            value: formatMoney(
              state.metadata.metaNumber('totalLoanBalance') ?? 0,
              currency: currency,
            ),
            semanticValue: null,
          ),
        ],
      ),
      itemBuilder: (context, loan, _) => BusinessLoanRow(
        key: ValueKey(loan.id),
        loan: loan,
        currency: currency,
      ),
      emptyBuilder: (context, shown) => ReportEmptyCard(
        icon: Symbols.storefront_rounded,
        emptyTitle: l10n.repNoBusinessLoans,
        search: shown.search,
        filtered: shown.filter != null,
        allTime: shown.isAllTime,
        onClearSearch: reportSearch.clear,
        onClearFilters: () => _setFilter(null),
        onShowAll: () => showAllTime(ReportPeriods.businessLoans),
      ),
    );
  }
}
