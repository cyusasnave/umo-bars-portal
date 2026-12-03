import 'dart:async';

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/export/export_sheet.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/utils/session_period.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_export.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_list_frame.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_period.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_states.dart';
import 'package:umo_bars_portal/features/reports/statements/application/statement_providers.dart';
import 'package:umo_bars_portal/features/reports/statements/data/statement_data.dart';
import 'package:umo_bars_portal/features/reports/statements/export/statement_pdf_writer.dart';
import 'package:umo_bars_portal/features/reports/statements/presentation/statement_filter_sheet.dart';
import 'package:umo_bars_portal/features/reports/statements/presentation/statement_widgets.dart';

export 'package:umo_bars_portal/features/reports/statements/data/statement_data.dart'
    show StatementKind;

/// Balance sheet, Income statement or Cash flow statement (Canvas 6
/// Statement), pushed in the Reports tab (tab bar kept): the period button
/// ("As of" on the balance sheet), Year and Category filters, the PDF
/// export (EXPORT), then the statement as the API sends it.
class StatementScreen extends ConsumerStatefulWidget {
  const StatementScreen({super.key, required this.kind});

  final StatementKind kind;

  @override
  ConsumerState<StatementScreen> createState() => _StatementScreenState();
}

class _StatementScreenState extends ConsumerState<StatementScreen> {
  final _keeper = FiguresKeeper<StatementData>((d) => d.businessId);

  StatementFilters _filters = StatementFilters.none;

  /// Open groups ("category|group"), kept across reloads; null until the
  /// first figures arrive (then the first group of the first card opens).
  Set<String>? _open;

  bool get _balance => widget.kind == StatementKind.balance;

  PeriodScope get _scope => switch (widget.kind) {
    StatementKind.balance => ReportPeriods.balanceSheet,
    StatementKind.income => ReportPeriods.incomeStatement,
    StatementKind.cashflow => ReportPeriods.cashFlow,
  };

  Gate get _exportGate => switch (widget.kind) {
    StatementKind.balance => ReportsGates.balanceSheetExport,
    StatementKind.income => ReportsGates.incomeStatementExport,
    StatementKind.cashflow => ReportsGates.cashFlowExport,
  };

  String _title(AppLocalizations l10n) => switch (widget.kind) {
    StatementKind.balance => l10n.repBalanceSheet,
    StatementKind.income => l10n.repIncomeStatement,
    StatementKind.cashflow => l10n.repCashFlow,
  };

  String _exportTitle(AppLocalizations l10n) => switch (widget.kind) {
    StatementKind.balance => l10n.repExportBalanceSheet,
    StatementKind.income => l10n.repExportIncomeStatement,
    StatementKind.cashflow => l10n.repExportCashFlow,
  };

  String _filterTitle(AppLocalizations l10n) => switch (widget.kind) {
    StatementKind.balance => l10n.repFilterBalanceSheet,
    StatementKind.income => l10n.repFilterIncomeStatement,
    StatementKind.cashflow => l10n.repFilterCashFlow,
  };

  String _loadingLabel(AppLocalizations l10n) => switch (widget.kind) {
    StatementKind.balance => l10n.repLoadingBalanceSheetA11y,
    StatementKind.income => l10n.repLoadingIncomeStatementA11y,
    StatementKind.cashflow => l10n.repLoadingCashFlowA11y,
  };

  ({StatementKind kind, StatementQuery query})? _key(Period? period) =>
      period == null
      ? null
      : (
          kind: widget.kind,
          query: StatementQuery(
            period: period,
            filters: _filters,
            asOf: _balance,
          ),
        );

  /// The balance sheet's start (As of today) or All time.
  Period? _widest() {
    final today = ref.read(businessDateProvider);
    if (today == null) return null;
    return Period.preset(
      _balance ? PeriodPreset.today : PeriodPreset.allTime,
      today,
    );
  }

  void _selectPeriod(Period period) {
    ref.read(screenPeriodProvider(_scope).notifier).select(period);
    scrollReportToTop(context);
  }

  /// Picking a date on the balance sheet clears its year: the server ignores
  /// the year whenever a date is sent (critic 15).
  void _periodChanged(Period _) {
    if (_balance && _filters.year != null) {
      setState(() => _filters = _filters.withYear(null));
    }
    scrollReportToTop(context);
  }

  /// Applying a year on the balance sheet puts the date back to today, so
  /// "As of 31/12/2025" is what is sent.
  void _applyFilters(StatementFilters next) {
    if (next == _filters) return;
    final yearChanged = next.year != null && next.year != _filters.year;
    setState(() => _filters = next);
    if (_balance && yearChanged) {
      final today = _widest();
      if (today != null) {
        ref.read(screenPeriodProvider(_scope).notifier).select(today);
      }
    }
    scrollReportToTop(context);
  }

  Future<void> _openFilter() async {
    final today = ref.read(businessDateProvider);
    if (today == null) return;
    final l10n = context.l10n;
    final picked = await showStatementFilterSheet(
      context,
      title: _filterTitle(l10n),
      applied: _filters,
      maxYear: today.year,
      clearedApplyLabel: l10n.repShowEverything,
    );
    if (picked != null && mounted) _applyFilters(picked);
  }

  void _dropStaleCategory() {
    if (_filters.categoryId == null) return;
    setState(() => _filters = _filters.withCategory(null, null));
    showUmoToast(context, context.l10n.repCategoryGone, error: true);
  }

  void _toggle(String key) {
    final open = {...?_open};
    if (!open.remove(key)) open.add(key);
    setState(() => _open = open);
  }

  void _toggleAll(StatementData data, bool openAll) {
    setState(() => _open = openAll ? data.expandableKeys.toSet() : {});
  }

  Future<void> _export(
    BuildContext button,
    StatementData data,
    Period period,
  ) async {
    final today = ref.read(businessDateProvider);
    if (today == null) return;
    final l10n = context.l10n;
    final f = UmoDateFormat(l10n, currentYear: today.year);
    final periodLabel = _balance
        ? asOfExportLabel(period, f, year: _filters.year)
        : period.label(f);
    final business =
        ref.read(sessionControllerProvider).config?.activeBusiness?.name ?? '';
    final title = _title(l10n);
    final doc = statementPdfDoc(
      l10n,
      data,
      title: title,
      subtitle: [
        business,
        periodLabel,
        if (_filters.year != null) '${_filters.year}',
        if (_filters.categoryId != null) _filters.categoryName ?? '',
      ].where((part) => part.trim().isNotEmpty).join(' · '),
    );
    await showExportSheet(
      button,
      title: _exportTitle(l10n),
      subtitle: statementExportSubtitle(
        l10n,
        period: periodLabel,
        filtered: !_filters.isEmpty,
      ),
      formats: const [ExportFormat.pdf],
      buildFile: (cancel, _) => writeStatementPdf(doc, cancelToken: cancel),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kind = widget.kind;
    ref.listen(activeBusinessIdProvider, (previous, next) {
      if (previous == next) return;
      setState(() {
        _filters = StatementFilters.none;
        _open = null;
      });
    });
    final businessId = ref.watch(activeBusinessIdProvider);
    final period = ref.watch(screenPeriodProvider(_scope));
    final key = _key(period);
    final AsyncValue<StatementData> value = key == null
        ? const AsyncLoading()
        : ref.watch(statementProvider(key));
    if (key != null) {
      ref.listen(statementProvider(key), (previous, next) {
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
    final data = shown.data;
    if (data != null && _open == null && !shown.dimmed) {
      final first = data.categories.isEmpty
          ? null
          : data.categories.first.groups.where((g) => g.expandable).firstOrNull;
      _open = {?first?.key};
    }

    final allowsExport = ref.watch(allowsProvider(_exportGate)) == true;
    final ValueChanged<BuildContext>? onExport =
        allowsExport &&
            period != null &&
            data != null &&
            !shown.dimmed &&
            !data.isEmpty
        ? (button) => unawaited(_export(button, data, period))
        : null;

    final widest = _widest();
    final atWidest = period != null && widest != null && period == widest;

    final controls = ReportControls(
      layout: ReportControlsLayout.inline,
      period: ReportPeriodButton(
        scope: _scope,
        asOf: _balance,
        asOfYear: _balance ? _filters.year : null,
        onChanged: _periodChanged,
      ),
      filterCount: _filters.count,
      onFilter: () => unawaited(_openFilter()),
      filters: statementFilterChips(l10n, _filters, onChanged: _applyFilters),
      onClearFilters: () => _applyFilters(StatementFilters.none),
      showClearAll: true,
      exportLabel: _exportTitle(l10n),
      onExport: onExport,
    );

    // The income statement's "Expand all" comes straight under the period
    // row: the board draws 6 pt between them, so 8 pt of the controls'
    // empty 10 pt bottom gap goes (the chips keep their own gap).
    final toggleFirst =
        kind == StatementKind.income &&
        _filters.isEmpty &&
        shown.error == null &&
        shown.refreshError == null &&
        data != null &&
        !data.isEmpty &&
        data.expandableKeys.isNotEmpty;

    final body = FiguresBody<StatementData>(
      shown: shown,
      skeleton: StatementSkeleton(
        label: _loadingLabel(l10n),
        check: kind == StatementKind.balance,
      ),
      onRetry: () {
        if (key != null) ref.invalidate(statementProvider(key));
      },
      isEmpty: (d) => d.isEmpty,
      empty: () => ReportEmptyCard(
        icon: statementIcon(kind),
        emptyTitle: l10n.repNothingInPeriod,
        search: '',
        filtered: !_filters.isEmpty,
        allTime: atWidest,
        filteredTitle: l10n.repNothingInPeriod,
        filteredBody: l10n.repTryCategoryOrYear,
        clearFiltersLabel: l10n.clearFilters,
        onClearFilters: () => _applyFilters(StatementFilters.none),
        showAllLabel: _balance ? l10n.repShowAsOfToday : l10n.repShowAllTime,
        onShowAll: widest == null ? null : () => _selectPeriod(widest),
      ),
      content: (d) => StatementContent(
        data: d,
        open: _open ?? const {},
        onToggle: _toggle,
        onToggleAll: (openAll) => _toggleAll(d, openAll),
      ),
    );

    return PushedScaffold.slivers(
      title: _title(l10n),
      backLabel: l10n.backTo(l10n.tabReports),
      spacing: 0,
      onRefresh: key == null
          ? null
          : () async {
              try {
                final reload = ref.refresh(statementProvider(key).future);
                await reload;
              } catch (_) {
                // The notice over the figures says it.
              }
            },
      slivers: [
        SliverToBoxAdapter(
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: toggleFirst ? 8 : 0),
            duration: UmoMotion.reduced(context)
                ? Duration.zero
                : UmoMotion.expand,
            curve: UmoMotion.ease,
            builder: (context, trim, child) =>
                _TrimBottom(trim: trim, child: child!),
            child: controls,
          ),
        ),
        SliverToBoxAdapter(child: body),
      ],
    );
  }
}

/// Lays [child] out whole but takes [trim] pt less height, dropping empty
/// space at its bottom so the next sliver starts higher.
class _TrimBottom extends SingleChildRenderObjectWidget {
  const _TrimBottom({required this.trim, required super.child});

  final double trim;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTrimBottom(trim);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTrimBottom renderObject,
  ) {
    renderObject.trim = trim;
  }
}

class _RenderTrimBottom extends RenderProxyBox {
  _RenderTrimBottom(this._trim);

  double _trim;
  set trim(double value) {
    if (value == _trim) return;
    _trim = value;
    markNeedsLayout();
  }

  Size _trimmed(BoxConstraints constraints, Size child) => constraints
      .constrain(Size(child.width, math.max(0, child.height - _trim)));

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return _trimmed(
      constraints,
      child.getDryLayout(constraints.copyWith(minHeight: 0)),
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints.copyWith(minHeight: 0), parentUsesSize: true);
    size = _trimmed(constraints, child.size);
  }
}
