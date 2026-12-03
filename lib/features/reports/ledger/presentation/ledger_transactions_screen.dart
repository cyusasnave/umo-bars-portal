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
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/utils/session_period.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/summary_figures.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/features/reports/ledger/application/ledger_query.dart';
import 'package:umo_bars_portal/features/reports/ledger/application/ledger_transactions_list.dart';
import 'package:umo_bars_portal/features/reports/ledger/data/ledger_data.dart';
import 'package:umo_bars_portal/features/reports/ledger/presentation/ledger_exports.dart';
import 'package:umo_bars_portal/features/reports/ledger/presentation/ledger_filter_sheet.dart';
import 'package:umo_bars_portal/features/reports/ledger/presentation/transaction_rows.dart';
import 'package:umo_bars_portal/features/reports/shared/data/api_money.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_list_frame.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_period.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_states.dart';

/// One ledger's transactions (`Routes.ledgerTransactions(id)`), pushed over
/// the general ledger with the tab bar kept. [seed] is the route's `extra`
/// (a [LedgerSeed] from the tapped row, or a bare name); without one (a deep
/// link) the name comes from GET /core/ledger/{id}, and a 404 or 403 shows
/// "This ledger is no longer available." (critic 21).
///
/// The ledger's name as the large title with "Transactions" under it; its
/// own period (All time first, not the general ledger's), Export (the
/// server's PDF; EXPORT and rows), the search, Year and Category filters,
/// the summary (Opening balance, Closing balance, Total debits, Total
/// credits from the metadata, as sent), the rows oldest first, and "{n}
/// transactions". Rows don't react to taps. A business switch leaves the
/// ledger behind: it belongs to the business the screen was opened in.
class LedgerTransactionsScreen extends ConsumerStatefulWidget {
  const LedgerTransactionsScreen({
    super.key,
    required this.ledgerId,
    this.seed,
  });

  final String ledgerId;
  final Object? seed;

  @override
  ConsumerState<LedgerTransactionsScreen> createState() =>
      _LedgerTransactionsScreenState();
}

class _LedgerTransactionsScreenState
    extends ConsumerState<LedgerTransactionsScreen> {
  final _search = TextEditingController();
  late final String? _businessId = ref.read(activeBusinessIdProvider);
  bool _filtering = false;

  String get _id => widget.ledgerId;

  LedgerTransactionsArgs get _args => (ledgerId: _id, businessId: _businessId);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _applyFilters(LedgerFilters filters) {
    ref.read(ledgerTransactionsFiltersProvider(_id).notifier).apply(filters);
    scrollReportToTop(context);
  }

  Future<void> _openFilter() async {
    if (_filtering) return;
    _filtering = true;
    try {
      final picked = await showLedgerFilterSheet(
        context,
        applied: ref.read(ledgerTransactionsFiltersProvider(_id)),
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
        .read(ledgerTransactionsPeriodProvider.notifier)
        .select(Period.preset(PeriodPreset.allTime, today));
    scrollReportToTop(context);
  }

  void _backToLedger() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.generalLedger);
    }
  }

  void _onState(
    PagedState<LedgerTransaction, LedgerQuery>? previous,
    PagedState<LedgerTransaction, LedgerQuery> next,
  ) {
    final error = next.error;
    if (error is! NotFoundException || identical(error, previous?.error)) {
      return;
    }
    final filters = ref.read(ledgerTransactionsFiltersProvider(_id));
    if (filters.categoryId == null) return;
    _applyFilters(filters.withCategory(null, null));
    showUmoToast(context, context.l10n.repCategoryGone, error: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final seed = LedgerSeed.from(widget.seed);
    final active = ref.watch(activeBusinessIdProvider);
    final opened = _businessId;
    final moved = opened != null && active != null && active != opened;

    String? name = seed?.name;
    var gone = moved;
    var nameFailed = false;
    if (seed == null) {
      final lookup = ref.watch(ledgerNameProvider(_id));
      name = lookup.value;
      final error = lookup.hasError && !lookup.isLoading ? lookup.error : null;
      if (error is NotFoundException || error is ForbiddenException) {
        gone = true;
      } else if (error != null || (lookup.hasValue && name == null)) {
        nameFailed = true;
      }
    }

    if (gone) {
      return PushedScaffold(
        title: name ?? l10n.repTransactions,
        backLabel: l10n.backTo(l10n.repGeneralLedger),
        children: [
          ReportStateCard(
            icon: Symbols.menu_book_rounded,
            title: l10n.repLedgerGone,
            linkLabel: l10n.backTo(l10n.repGeneralLedger),
            onLink: _backToLedger,
          ),
        ],
      );
    }

    ref.listen(ledgerTransactionsProvider(_args), _onState);
    final state = ref.watch(ledgerTransactionsProvider(_args));
    final notifier = ref.read(ledgerTransactionsProvider(_args).notifier);
    final filters = ref.watch(ledgerTransactionsFiltersProvider(_id));
    final currency = ref.watch(currencyCodeProvider);
    final today = ref.watch(businessDateProvider);
    final dates = UmoDateFormat(
      l10n,
      currentYear: (today ?? DateTime.now()).year,
    );
    final canExport =
        ref.watch(allowsProvider(ReportsGates.ledgerTransactionsExport)) ==
        true;

    // The title waits for the name on a deep link; without one, the
    // portal's own fallback.
    final title = name ?? (nameFailed ? l10n.repTransactions : '');

    return ReportListFrame<LedgerTransaction, LedgerQuery>(
      title: title,
      subtitle: nameFailed ? null : l10n.repTransactions,
      subtitleGap: 4,
      controlsTopGap: 8,
      backLabel: l10n.backTo(l10n.repGeneralLedger),
      state: state,
      period: ReportPeriodButton(
        scope: ReportPeriods.ledgerTransactions,
        onChanged: (_) => scrollReportToTop(context),
      ),
      loadingLabel: l10n.repLoadingTransactionsA11y,
      search: ReportSearch(
        controller: _search,
        placeholder: l10n.repSearchTransactions,
        onQuery: (text) {
          ref.read(ledgerTransactionsSearchProvider(_id).notifier).set(text);
          scrollReportToTop(context);
        },
      ),
      filterCount: filters.count,
      onFilter: () => unawaited(_openFilter()),
      filters: _chips(context, filters),
      onClearFilters: () => _applyFilters(LedgerFilters.none),
      showClearAll: true,
      canExport: canExport,
      exportLabel: l10n.repExportTransactions,
      onExport: (button) => unawaited(
        exportLedgerTransactions(
          button,
          ref,
          ledgerId: _id,
          ledgerName: name,
          query: state.query,
        ),
      ),
      summary: (context, state) => _summary(context, state, currency),
      countText: l10n.repCountTransactions,
      onRefresh: () async {
        // A failed name lookup (not the 404/403 "gone" case) asks again.
        if (seed == null && nameFailed) {
          ref.invalidate(ledgerNameProvider(_id));
        }
        await notifier.refresh();
      },
      onLoadMore: () => unawaited(notifier.loadMore()),
      onRetryMore: () => unawaited(notifier.retryMore()),
      itemBuilder: (context, row, index) => TransactionRowTile(
        key: ValueKey(row.key ?? index),
        row: row,
        currency: currency,
        dates: dates,
      ),
      emptyBuilder: (context, shown) => ReportEmptyCard(
        icon: Symbols.menu_book_rounded,
        emptyTitle: l10n.repTransactionsEmpty,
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

  /// Opening balance, Closing balance / Total debits, Total credits, in
  /// that order whatever order the server sent (critic 28), each as sent;
  /// a bare number takes a sibling's currency code. Shown over an empty
  /// result too (opening and closing can be non-zero).
  Widget? _summary(
    BuildContext context,
    PagedState<LedgerTransaction, LedgerQuery> state,
    String currency,
  ) {
    final meta = state.metadata;
    if (meta.isEmpty) return null;
    final l10n = context.l10n;
    final values = [
      (l10n.repOpeningBalance, meta['openingBalance']),
      (l10n.repClosingBalance, meta['closingBalance']),
      (l10n.repTotalDebits, meta['totalDebits']),
      (l10n.repTotalCredits, meta['totalCredits']),
    ];
    final code =
        firstApiCurrencyCode([for (final (_, value) in values) value]) ??
        currency;
    return SummaryFigures(
      figures: [
        for (final (label, value) in values)
          (
            label: label,
            value: apiDisplayAmount(value, currency: code),
            semanticValue: spokenApiMoney(l10n, value, currency: code),
          ),
      ],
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
