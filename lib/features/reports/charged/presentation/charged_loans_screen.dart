import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/utils/session_period.dart';
import 'package:umo_bars_portal/core/widgets/choice_list_sheet.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/summary_figures.dart';
import 'package:umo_bars_portal/core/widgets/text_tabs.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/reports/charged/application/charged_lists.dart';
import 'package:umo_bars_portal/features/reports/charged/presentation/charged_exports.dart';
import 'package:umo_bars_portal/features/reports/charged/presentation/charged_rows.dart';
import 'package:umo_bars_portal/features/reports/charged/presentation/revert_charge_flow.dart';
import 'package:umo_bars_portal/features/reports/shared/data/loan_charges_data.dart';
import 'package:umo_bars_portal/features/reports/shared/data/reports_changed.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_list_frame.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_period.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_states.dart';

/// Charged loans (`Routes.chargedLoans()`, Canvas 6 ChargedLoans), pushed
/// over Client loans with the tab bar kept: back to Client loans, "+ Charge
/// to employee" (ReportsGates.charge), the Active · Reverted tabs, then one
/// "Date charged" period, the search and the server filter shared by both
/// tabs, the "Total charged" of the current tab (from the API), the rows
/// and "{n} charges". A row opens its details, where an active charge can be
/// reverted (ReportsGates.revert); Export (EXPORT, rows on screen) shares
/// the current tab's query.
///
/// [tab] is the raw `?tab=` query, read again on every route update:
/// `Routes.chargedTabReverted` opens Reverted, anything else Active. A tab
/// tap replaces the route with its `tab` (same page, so [didUpdateWidget]),
/// and `go(Routes.chargedLoans())` always lands on Active. Each tab keeps its
/// rows while the screen is open.
class ChargedLoansScreen extends ConsumerStatefulWidget {
  const ChargedLoansScreen({super.key, this.tab});

  final String? tab;

  @override
  ConsumerState<ChargedLoansScreen> createState() => _ChargedLoansScreenState();
}

class _ChargedLoansScreenState extends ConsumerState<ChargedLoansScreen> {
  late ChargedTab _tab = ChargedTab.parse(widget.tab);
  final _kept = <ChargedTab>{};
  final _search = TextEditingController();

  /// Reverted charges fading out of Active; their rows go with the reload.
  final _leaving = <String>{};
  final _left = <String>{};
  bool _inFlow = false;

  @override
  void initState() {
    super.initState();
    _search.text = ref.read(chargedSearchProvider);
    _keep(_tab);
  }

  @override
  void didUpdateWidget(ChargedLoansScreen old) {
    super.didUpdateWidget(old);
    if (old.tab != widget.tab) {
      final tab = ChargedTab.parse(widget.tab);
      if (tab != _tab) setState(() => _tab = tab);
      _keep(tab);
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// The list providers drop their rows when nothing listens: a tab shown
  /// once stays loaded (and reloads on its own) while the screen is open.
  void _keep(ChargedTab tab) {
    if (!_kept.add(tab)) return;
    ref.listenManual(chargedListProvider(tab), (_, _) {});
  }

  void _selectTab(ChargedTab tab) {
    if (tab == _tab) return;
    setState(() => _tab = tab);
    _keep(tab);
    // replace keeps the page key: a go after an imperative push (the hub,
    // Client loans) would swap in a new page and slide the screen in again.
    unawaited(
      GoRouter.of(context)
          .replace(Routes.chargedLoans(reverted: tab.isReverted)),
    );
  }

  Future<void> _flow(Future<void> Function() run) async {
    if (_inFlow) return;
    _inFlow = true;
    try {
      await run();
    } finally {
      _inFlow = false;
    }
  }

  void _onSearch(String text) {
    ref.read(chargedSearchProvider.notifier).set(text);
    scrollReportToTop(context);
  }

  void _clearSearch() {
    _search.clear();
    FocusScope.of(context).unfocus();
    _onSearch('');
  }

  void _setSeller(String? name) {
    ref.read(chargedSellerProvider.notifier).set(name);
    scrollReportToTop(context);
  }

  void _showAllTime() {
    final today = ref.read(businessDateProvider);
    if (today == null) return;
    ref
        .read(chargedPeriodProvider.notifier)
        .select(Period.preset(PeriodPreset.allTime, today));
    scrollReportToTop(context);
  }

  /// Filter by server: "Any server", then every user's name (server
  /// order), "Apply filter"; no count and no Clear all (board).
  void _openFilter() => unawaited(
    _flow(() async {
      final l10n = context.l10n;
      final repository = ref.read(lookupRepositoryProvider);
      final result = await showWhileSameBusiness(
        context,
        () => showChoiceListSheet<Seller, String>(
          context,
          title: l10n.repFilterByServer,
          initial: ref.read(chargedSellerProvider),
          anyLabel: l10n.repAnyServer,
          titleOf: (seller) => seller.name,
          valueOf: (seller) => seller.name,
          load: (cancelToken) => repository.sellers(cancelToken: cancelToken),
          applyLabel: l10n.repApplyFilter,
        ),
      );
      if (!mounted) return;
      if (result case FilterApplied(:final draft)) {
        if (draft != ref.read(chargedSellerProvider)) _setSeller(draft);
      }
    }),
  );

  /// "+ Charge to employee": the full-screen form over the tab bar. A form
  /// that charged pops with a result (anything but null or false): the
  /// list then shows Active at the top.
  void _charge() => unawaited(
    _flow(() async {
      final result = await context.push<Object?>(Routes.chargeNew);
      if (!mounted || result == null || result == false) return;
      _selectTab(ChargedTab.active);
      scrollReportToTop(context);
    }),
  );

  void _open(LoanCharge charge) => unawaited(
    _flow(() async {
      final outcome = await runChargedFlow(
        context,
        ref,
        charge: charge,
        canRevert: ref.read(allowsProvider(ReportsGates.revert)) == true,
      );
      if (outcome == null || !mounted) return;
      // The row leaves once the passcode sheet is down, with the toast.
      await umoSheetsClosed();
      if (!mounted) return;
      final l10n = context.l10n;
      if (outcome is RevertDone) {
        final visible =
            _tab == ChargedTab.active &&
            ref
                .read(chargedListProvider(ChargedTab.active))
                .items
                .any((c) => c.id == charge.id);
        if (visible) {
          setState(() => _leaving.add(charge.id));
        } else {
          ref.reportsChanged(const [ReportTopic.chargedLoans]);
        }
        showUmoToast(context, l10n.repRevertedToast);
      } else if (outcome is RevertGone) {
        showUmoToast(context, outcome.message, error: true);
      }
    }),
  );

  void _rowLeft(String id) {
    if (!mounted || !_left.add(id)) return;
    ref.reportsChanged(const [ReportTopic.chargedLoans]);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(activeBusinessIdProvider, (previous, next) {
      if (previous != next && (_leaving.isNotEmpty || _left.isNotEmpty)) {
        setState(() {
          _leaving.clear();
          _left.clear();
        });
      }
    });
    // Charged by / Reverted by in the details: loaded with the screen.
    ref.listen(employeesProvider, (_, _) {});

    final l10n = context.l10n;
    final tab = _tab;
    final state = ref.watch(chargedListProvider(tab));
    final controller = ref.read(chargedListProvider(tab).notifier);
    final seller = ref.watch(chargedSellerProvider);
    final currency = ref.watch(currencyCodeProvider);
    final today = ref.watch(businessDateProvider);
    final f = UmoDateFormat(
      l10n,
      currentYear: today?.year ?? DateTime.now().year,
    );
    final canCharge = ref.watch(allowsProvider(ReportsGates.charge)) == true;
    final canExport =
        ref.watch(allowsProvider(ReportsGates.chargedLoansExport)) == true;

    return ReportListFrame<LoanCharge, ChargedQuery>(
      title: l10n.repChargedLoans,
      backLabel: l10n.backTo(l10n.titleClientLoans),
      actions: [
        if (canCharge)
          UmoCircleButton.compact(
            icon: Symbols.add_rounded,
            label: l10n.repChargeToEmployee,
            onTap: _charge,
          ),
      ],
      state: state,
      top: UmoTextTabs<ChargedTab>(
        tabs: [
          (ChargedTab.active, l10n.repTabActive),
          (ChargedTab.reverted, l10n.repTabReverted),
        ],
        selected: tab,
        onChanged: _selectTab,
        semanticLabel: l10n.repChargedLoans,
      ),
      period: ReportPeriodButton(
        scope: ReportPeriods.chargedLoans,
        title: l10n.repDateCharged,
        semanticLabelOf: l10n.repDateChargedA11y,
        onChanged: (_) => scrollReportToTop(context),
      ),
      search: ReportSearch(
        controller: _search,
        placeholder: l10n.repSearchClientOrEmployee,
        onQuery: _onSearch,
      ),
      filterCount: seller == null ? 0 : 1,
      onFilter: _openFilter,
      filters: [
        if (seller != null)
          AppliedFilter(
            label: l10n.repChipServer(seller),
            semanticLabel: l10n.removeFilterA11y(seller),
            onRemove: () => _setSeller(null),
          ),
      ],
      canExport: canExport,
      exportLabel: l10n.repExportChargedLoans,
      onExport: (button) => unawaited(
        showWhileSameBusiness<void>(
          button,
          () => exportChargedLoans(button, ref, state.query),
        ),
      ),
      summary: (context, state) => UmoCard(
        child: SummaryFigure.single(
          label: l10n.repTotalCharged,
          value: formatMoney(
            state.metadata.metaNumber('totalCharged') ?? 0,
            currency: currency,
          ),
          padding: const EdgeInsets.all(16),
        ),
      ),
      countText: l10n.repCountCharges,
      loadingLabel: l10n.repLoadingChargedLoansA11y,
      itemBuilder: (context, charge, index) => ChargedRow(
        key: ValueKey(charge.id),
        charge: charge,
        format: f,
        currency: currency,
        onTap: () => _open(charge),
        leaving: !charge.reverted && _leaving.contains(charge.id),
        onLeft: () => _rowLeft(charge.id),
      ),
      emptyBuilder: (context, shown) => ReportEmptyCard(
        icon: Symbols.badge_rounded,
        emptyTitle: shown.reverted
            ? l10n.repNoRevertedCharges
            : l10n.repNoActiveCharges,
        emptyBody: l10n.repTryPeriodOrServer,
        filteredBody: l10n.repTryPeriodOrServer,
        search: shown.search,
        filtered: shown.filtered,
        allTime: shown.allTime,
        onClearSearch: _clearSearch,
        onClearFilters: () => _setSeller(null),
        onShowAll: _showAllTime,
      ),
      onRefresh: controller.refresh,
      onLoadMore: () => unawaited(controller.loadMore()),
      onRetryMore: () => unawaited(controller.retryMore()),
    );
  }
}
