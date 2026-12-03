import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/widgets/choice_list_sheet.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_picker_sheet.dart';
import 'package:umo_bars_portal/core/widgets/filter_sheet.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/features/reports/lists/application/report_lists.dart';

/// A filter sheet's answer: the value to apply (null = any), or null for the
/// whole record when the sheet was closed (or the business switched).
typedef ReportFilterPick<F> = ({F? value});

ReportFilterPick<F>? _picked<F>(FilterSheetResult<F?>? result) =>
    switch (result) {
      FilterApplied(:final draft) => (value: draft),
      _ => null,
    };

/// "Filter by product" (InvProduct): the sheet-tone search, "Any product"
/// then every product (one row per product, never a variant: the server
/// compares the product's name exactly), 20 a page, and "Show 2 movements"
/// counted with the list's period and search ("Nothing matches" at 0).
Future<ReportFilterPick<String>?> pickReportProduct(
  BuildContext context,
  WidgetRef ref, {
  required InventoryReportController controller,
  required String? applied,
  int? appliedCount,
}) async {
  final l10n = context.l10n;
  final lookups = ref.read(lookupRepositoryProvider);
  final result = await showWhileSameBusiness(
    context,
    () => showChoiceListSheet<ProductOption, String>(
      context,
      title: l10n.repFilterByProduct,
      initial: applied,
      anyLabel: l10n.ordersFilterAnyProduct,
      titleOf: (p) => p.name,
      valueOf: (p) => p.name,
      search: lookups.productOptions,
      idOf: (p) => p.id.isEmpty ? null : p.id,
      searchPlaceholder: l10n.pickerSearchProducts,
      count: controller.count,
      showLabel: l10n.repShowMovements,
      noMatchLabel: l10n.repNothingMatches,
      fallbackLabel: l10n.repShowMovementsNoCount,
      initialCount: appliedCount,
    ),
  );
  return _picked(result);
}

/// "Filter by year" (ListFilter): the YEAR card with its wheel open, "Any
/// year" then T's year back to 2024, and "Show 3 ledgers" counted with the
/// list's period and search. No "Clear all": "Any year" clears.
Future<ReportFilterPick<int>?> pickReportYear(
  BuildContext context,
  WidgetRef ref, {
  required BusinessLoansController controller,
  required int? applied,
  int? appliedCount,
}) async {
  final today = ref.read(businessDateProvider);
  if (today == null) return null;
  final l10n = context.l10n;
  final result = await showWhileSameBusiness(
    context,
    () => showFilterSheet<int?>(
      context,
      title: l10n.repFilterByYear,
      initial: applied,
      cleared: null,
      showClearAll: false,
      sections: (context, scope) => [
        YearPickerSection(
          value: scope.draft,
          onChanged: scope.update,
          maxYear: today.year,
        ),
      ],
      count: controller.count,
      showLabel: l10n.repShowLedgers,
      noMatchLabel: l10n.repNothingMatches,
      fallbackLabel: l10n.repShowLedgersNoCount,
      initialCount: appliedCount,
    ),
  );
  return _picked(result);
}

/// "Filter by server" (LoansFilter): "Any server" then every user of the
/// business ("First Last", else the username), read once per opening, and
/// "Show 2 clients" counted with the list's period and search ("No loans by
/// this server" at 0). The server matches the name with "contains", as the
/// portal does.
Future<ReportFilterPick<String>?> pickReportServer(
  BuildContext context,
  WidgetRef ref, {
  required ClientLoansController controller,
  required String? applied,
  int? appliedCount,
}) async {
  final l10n = context.l10n;
  final lookups = ref.read(lookupRepositoryProvider);
  final result = await showWhileSameBusiness(
    context,
    () => showChoiceListSheet<Seller, String>(
      context,
      title: l10n.repFilterByServer,
      initial: applied,
      anyLabel: l10n.repAnyServer,
      titleOf: (s) => s.name,
      valueOf: (s) => s.name,
      load: (cancel) async => [
        for (final seller in await lookups.sellers(cancelToken: cancel))
          if (seller.name.trim().isNotEmpty) seller,
      ],
      count: controller.count,
      showLabel: l10n.repShowClients,
      noMatchLabel: l10n.repNoLoansByServer,
      fallbackLabel: l10n.repShowClientsNoCount,
      initialCount: appliedCount,
    ),
  );
  return _picked(result);
}
