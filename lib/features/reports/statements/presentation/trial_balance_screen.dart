import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/utils/session_period.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_list_frame.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_period.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_states.dart';
import 'package:umo_bars_portal/features/reports/statements/application/statement_providers.dart';
import 'package:umo_bars_portal/features/reports/statements/data/trial_balance_data.dart';
import 'package:umo_bars_portal/features/reports/statements/presentation/statement_filter_sheet.dart';
import 'package:umo_bars_portal/features/reports/statements/presentation/statement_widgets.dart';
import 'package:umo_bars_portal/features/reports/statements/presentation/trial_balance_rows.dart';

/// Trial balance (Canvas 6 TrialBalance), pushed in the Reports tab (tab bar
/// kept): the period, Year and Category filters, then every account's
/// debits and credits with the server's Total row. No export, no search.
class TrialBalanceScreen extends ConsumerStatefulWidget {
  const TrialBalanceScreen({super.key});

  @override
  ConsumerState<TrialBalanceScreen> createState() => _TrialBalanceScreenState();
}

class _TrialBalanceScreenState extends ConsumerState<TrialBalanceScreen> {
  static const _scope = ReportPeriods.trialBalance;

  final _keeper = FiguresKeeper<TrialBalanceData>((d) => d.businessId);

  StatementFilters _filters = StatementFilters.none;

  Period? _allTime() {
    final today = ref.read(businessDateProvider);
    return today == null ? null : Period.preset(PeriodPreset.allTime, today);
  }

  void _applyFilters(StatementFilters next) {
    if (next == _filters) return;
    setState(() => _filters = next);
    scrollReportToTop(context);
  }

  Future<void> _openFilter() async {
    final today = ref.read(businessDateProvider);
    if (today == null) return;
    final picked = await showStatementFilterSheet(
      context,
      title: context.l10n.repFilterTrialBalance,
      applied: _filters,
      maxYear: today.year,
    );
    if (picked != null && mounted) _applyFilters(picked);
  }

  void _dropStaleCategory() {
    if (_filters.categoryId == null) return;
    setState(() => _filters = _filters.withCategory(null, null));
    showUmoToast(context, context.l10n.repCategoryGone, error: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    ref.listen(activeBusinessIdProvider, (previous, next) {
      if (previous != next) setState(() => _filters = StatementFilters.none);
    });
    final businessId = ref.watch(activeBusinessIdProvider);
    final period = ref.watch(screenPeriodProvider(_scope));
    final query = period == null
        ? null
        : StatementQuery(period: period, filters: _filters);
    final AsyncValue<TrialBalanceData> value = query == null
        ? const AsyncLoading()
        : ref.watch(trialBalanceProvider(query));
    if (query != null) {
      ref.listen(trialBalanceProvider(query), (previous, next) {
        final error = next.error;
        if (!next.isLoading && error != null && isStaleCategoryError(error)) {
          _dropStaleCategory();
        }
      });
    }
    final shown = _keeper.resolve(
      value,
      businessId,
      handled: (error) =>
          _filters.categoryId != null && isStaleCategoryError(error),
    );
    final allTime = _allTime();

    final controls = ReportControls(
      layout: ReportControlsLayout.inline,
      period: ReportPeriodButton(
        scope: _scope,
        onChanged: (_) => scrollReportToTop(context),
      ),
      filterCount: _filters.count,
      onFilter: () => unawaited(_openFilter()),
      filters: statementFilterChips(l10n, _filters, onChanged: _applyFilters),
      onClearFilters: () => _applyFilters(StatementFilters.none),
      showClearAll: true,
    );

    final body = FiguresBody<TrialBalanceData>(
      shown: shown,
      skeleton: TrialBalanceSkeleton(label: l10n.repLoadingTrialBalanceA11y),
      onRetry: () {
        if (query != null) ref.invalidate(trialBalanceProvider(query));
      },
      isEmpty: (d) => d.isEmpty,
      empty: () => ReportEmptyCard(
        icon: Symbols.balance_rounded,
        emptyTitle: l10n.repNothingInPeriod,
        search: '',
        filtered: !_filters.isEmpty,
        allTime: period?.preset == PeriodPreset.allTime,
        filteredTitle: l10n.repNothingInPeriod,
        filteredBody: l10n.repTryCategoryOrYear,
        clearFiltersLabel: l10n.clearFilters,
        onClearFilters: () => _applyFilters(StatementFilters.none),
        onShowAll: allTime == null
            ? null
            : () {
                ref.read(screenPeriodProvider(_scope).notifier).select(allTime);
                scrollReportToTop(context);
              },
      ),
      content: (d) => TrialBalanceCard(data: d),
    );

    return PushedScaffold.slivers(
      title: l10n.repTrialBalance,
      backLabel: l10n.backTo(l10n.tabReports),
      spacing: 0,
      onRefresh: query == null
          ? null
          : () async {
              try {
                final reload = ref.refresh(trialBalanceProvider(query).future);
                await reload;
              } catch (_) {
                // The notice over the rows says it.
              }
            },
      slivers: [
        SliverToBoxAdapter(child: controls),
        SliverToBoxAdapter(child: body),
      ],
    );
  }
}
