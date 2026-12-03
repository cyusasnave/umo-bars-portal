import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/utils/session_period.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/features/reports/ledger/application/general_ledger_list.dart';
import 'package:umo_bars_portal/features/reports/ledger/application/ledger_query.dart';
import 'package:umo_bars_portal/features/reports/ledger/data/ledger_data.dart';
import 'package:umo_bars_portal/features/reports/ledger/presentation/ledger_exports.dart';
import 'package:umo_bars_portal/features/reports/ledger/presentation/ledger_filter_sheet.dart';
import 'package:umo_bars_portal/features/reports/ledger/presentation/ledger_rows.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_list_frame.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_period.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_states.dart';

/// General ledger (`Routes.generalLedger`), pushed in the Reports tab with
/// the tab bar kept: every ledger with entries in the period, by name, with
/// its balance, code, and total debits and credits (amounts as the API
/// sends them). Period (All time first, kept for the session), Export (PDF,
/// Excel, CSV; EXPORT and rows), the name-or-code search, Year and Category
/// filters with their chips, and "{n} ledgers" under the list. No ledger
/// balance total (owner, 2/12). A row opens its transactions.
class GeneralLedgerScreen extends ConsumerStatefulWidget {
  const GeneralLedgerScreen({super.key});

  @override
  ConsumerState<GeneralLedgerScreen> createState() =>
      _GeneralLedgerScreenState();
}

class _GeneralLedgerScreenState extends ConsumerState<GeneralLedgerScreen> {
  final _search = TextEditingController();
  bool _filtering = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _applyFilters(LedgerFilters filters) {
    ref.read(generalLedgerFiltersProvider.notifier).apply(filters);
    scrollReportToTop(context);
  }

  Future<void> _openFilter() async {
    if (_filtering) return;
    _filtering = true;
    try {
      final picked = await showLedgerFilterSheet(
        context,
        applied: ref.read(generalLedgerFiltersProvider),
      );
      if (picked == null || !mounted) return;
      _applyFilters(picked);
    } finally {
      _filtering = false;
    }
  }

  void _showAllTime() {
    final today = ref.read(businessDateProvider);
    if (today == null) return;
    ref
        .read(generalLedgerPeriodProvider.notifier)
        .select(Period.preset(PeriodPreset.allTime, today));
    scrollReportToTop(context);
  }

  void _open(LedgerRow ledger) {
    if (ledger.id.isEmpty) return;
    unawaited(
      context.push(
        Routes.ledgerTransactions(ledger.id),
        extra: LedgerSeed(name: ledger.name, code: ledger.code),
      ),
    );
  }

  /// A category deleted since it was applied makes the server answer 404
  /// for the whole list: drop it and reload (critic 40).
  void _onState(
    PagedState<LedgerRow, LedgerQuery>? previous,
    PagedState<LedgerRow, LedgerQuery> next,
  ) {
    final error = next.error;
    if (error is! NotFoundException || identical(error, previous?.error)) {
      return;
    }
    final filters = ref.read(generalLedgerFiltersProvider);
    if (filters.categoryId == null) return;
    _applyFilters(filters.withCategory(null, null));
    showUmoToast(context, context.l10n.repCategoryGone, error: true);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(generalLedgerProvider, _onState);
    ref.listen(activeBusinessIdProvider, (previous, next) {
      if (previous != next && previous != null) {
        ref.read(generalLedgerFiltersProvider.notifier).clear();
      }
    });
    final l10n = context.l10n;
    final state = ref.watch(generalLedgerProvider);
    final notifier = ref.read(generalLedgerProvider.notifier);
    final filters = ref.watch(generalLedgerFiltersProvider);
    final currency = ref.watch(currencyCodeProvider);
    final canExport =
        ref.watch(allowsProvider(ReportsGates.generalLedgerExport)) == true;

    return ReportListFrame<LedgerRow, LedgerQuery>(
      title: l10n.repGeneralLedger,
      backLabel: l10n.backTo(l10n.tabReports),
      state: state,
      period: ReportPeriodButton(
        scope: ReportPeriods.generalLedger,
        onChanged: (_) => scrollReportToTop(context),
      ),
      loadingLabel: l10n.repLoadingGeneralLedgerA11y,
      search: ReportSearch(
        controller: _search,
        placeholder: l10n.repSearchNameOrCode,
        onQuery: (text) {
          ref.read(generalLedgerSearchProvider.notifier).set(text);
          scrollReportToTop(context);
        },
      ),
      filterCount: filters.count,
      onFilter: () => unawaited(_openFilter()),
      filters: _chips(context, filters),
      onClearFilters: () => _applyFilters(LedgerFilters.none),
      showClearAll: true,
      canExport: canExport,
      exportLabel: l10n.repExportGeneralLedger,
      onExport: (button) =>
          unawaited(exportGeneralLedger(button, ref, query: state.query)),
      countText: l10n.repCountLedgers,
      onRefresh: notifier.refresh,
      onLoadMore: () => unawaited(notifier.loadMore()),
      onRetryMore: () => unawaited(notifier.retryMore()),
      itemBuilder: (context, ledger, _) => LedgerRowTile(
        key: ValueKey(ledger.id),
        ledger: ledger,
        currency: currency,
        onTap: () => _open(ledger),
      ),
      emptyBuilder: (context, shown) => ReportEmptyCard(
        icon: Symbols.menu_book_rounded,
        emptyTitle: l10n.repLedgersEmpty,
        search: shown.search,
        filtered: !shown.filters.isEmpty,
        allTime: shown.allTime,
        onClearSearch: _search.clear,
        filteredTitle: shown.allTime
            ? l10n.repNothingMatches
            : l10n.repNothingInPeriod,
        filteredBody: l10n.repTryCategoryOrYear,
        clearFiltersLabel: l10n.clearFilters,
        onClearFilters: () => _applyFilters(LedgerFilters.none),
        onShowAll: _showAllTime,
      ),
    );
  }

  List<AppliedFilter> _chips(BuildContext context, LedgerFilters filters) {
    final l10n = context.l10n;
    final year = filters.year;
    final category = filters.categoryId;
    return [
      if (year != null)
        AppliedFilter(
          label: l10n.repChipYear('$year'),
          onRemove: () => _applyFilters(filters.withYear(null)),
        ),
      if (category != null)
        AppliedFilter(
          label: l10n.repChipCategory(filters.categoryName ?? ''),
          onRemove: () => _applyFilters(filters.withCategory(null, null)),
        ),
    ];
  }
}
