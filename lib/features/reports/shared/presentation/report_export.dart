import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/export/export_fetch.dart';
import 'package:umo_bars_portal/core/export/export_sheet.dart';
import 'package:umo_bars_portal/core/export/export_table.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/reports/shared/data/api_money.dart';

export 'package:umo_bars_portal/core/export/export_fetch.dart'
    show ExportPageFetch;
export 'package:umo_bars_portal/core/export/export_table.dart'
    show ExportFormat, ExportTable, exportNumber;

/// Builds a report's table from every fetched row, for the picked [format]
/// (API money strings stay strings in the PDF and become numbers in Excel
/// and CSV: see [apiMoneyCell]).
typedef ReportTableBuilder<T> = ExportTable Function(
  List<T> rows,
  ExportFormat format,
);

/// Exports a report list's current query through the kit's sheet (critic
/// 46, 49): [title] ("Export inventory report"), [subtitle] ("5 movements ·
/// All time · Primus 72 cl", see [reportExportSubtitle]; Charged loans has
/// none), PDF / Excel / CSV ([formats]), then every row read with
/// [fetchAllPages] (200 a page, 3 at a time, deduplicated by [idOf]:
/// `ledger_id|supplier_id`, `client_id`, `ledger_id`, `id`) and written in
/// the isolate with the business currency. Call it with the Export
/// button's context (the iPad share popover points at it).
///
/// The caller checks EXPORT and rows > 0 first (the button is hidden
/// otherwise).
Future<void> showReportExport<T>(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  String? subtitle,
  required ExportPageFetch<T> fetch,
  required ReportTableBuilder<T> table,
  Object? Function(T row)? idOf,
  List<ExportFormat> formats = ExportFormat.values,
}) {
  final currency = ref.read(currencyCodeProvider);
  return showExportSheet(
    context,
    title: title,
    subtitle: subtitle,
    formats: formats,
    buildFile: (cancelToken, format) async {
      final rows = await fetchAllPages<T>(
        fetch,
        cancelToken: cancelToken,
        idOf: idOf,
      );
      return buildExportFile(
        table(rows, format),
        format,
        currency: currency,
        cancelToken: cancelToken,
      );
    },
  );
}

/// A pre-formatted API amount as an export cell: the API's own string in a
/// PDF ("RWF -50,000", a bare number in full with [currency]); the number
/// in Excel and CSV, so a sheet can add them up. Don't list these columns
/// in `moneyColumns` (the PDF would format numbers, not strings, anyway).
Object? apiMoneyCell(Object? value, ExportFormat format, {String? currency}) {
  if (value == null) return null;
  if (format == ExportFormat.pdf) {
    return apiDisplayAmount(value, currency: currency);
  }
  return exportNumber(apiMoneyNumber(value));
}

/// The list export sheet's subtitle (count first, as the board): "{count} ·
/// {period}", or "{count} · {period} · {filter}" with the applied filter's
/// value ("5 movements · All time · Primus 72 cl").
String reportExportSubtitle(
  AppLocalizations l10n, {
  required String count,
  required String period,
  String? filter,
}) => filter == null || filter.trim().isEmpty
    ? l10n.repExportSubtitle(count, period)
    : l10n.repExportSubtitleFiltered(count, period, filter);

/// A statement's export subtitle: "{period} · laid out as on the screen",
/// with " · filtered" before "laid out" when a year or category is applied.
String statementExportSubtitle(
  AppLocalizations l10n, {
  required String period,
  required bool filtered,
}) => filtered
    ? l10n.repStatementExportSubFiltered(period)
    : l10n.repStatementExportSub(period);
