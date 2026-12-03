import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/features/reports/lists/application/report_lists.dart';
import 'package:umo_bars_portal/features/reports/lists/data/business_loans_data.dart';
import 'package:umo_bars_portal/features/reports/lists/data/inventory_report_data.dart';
import 'package:umo_bars_portal/features/reports/lists/presentation/report_rows.dart';
import 'package:umo_bars_portal/features/reports/shared/data/client_loans_data.dart';
import 'package:umo_bars_portal/features/reports/shared/data/report_labels.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_export.dart';

/// Dates in files always carry the year: "Sun 29/11/2026".
UmoDateFormat _fileDates(AppLocalizations l10n) =>
    UmoDateFormat(l10n, currentYear: -1);

/// "5 movements · All time" (+ " · Primus 72 cl" when filtered): the period
/// by its name, a custom range by its span.
String _subtitle(
  BuildContext context,
  ReportQuery<Object?> query, {
  required String count,
  required int currentYear,
  String? filter,
}) {
  final l10n = context.l10n;
  final f = UmoDateFormat(l10n, currentYear: currentYear);
  final period = query.period;
  final name = period == null
      ? l10n.periodAllTime
      : (period.name(f) ?? period.span(f));
  return reportExportSubtitle(l10n, count: count, period: name, filter: filter);
}

/// "Export inventory report": every movement of the query on screen as
/// Date · Product name · Product code · Action · Operation · Quantity ·
/// Remaining stock quantity (quantities as shown, with the unit).
Future<void> exportInventoryReport(
  BuildContext context,
  WidgetRef ref, {
  required InventoryReportController controller,
  required ReportQuery<String> query,
  required int total,
  required int currentYear,
}) {
  final l10n = context.l10n;
  final files = _fileDates(l10n);
  return showWhileSameBusiness(
    context,
    () => showReportExport<InventoryMovement>(
      context,
      ref,
      title: l10n.repExportInventory,
      subtitle: _subtitle(
        context,
        query,
        count: l10n.repCountMovements(total),
        currentYear: currentYear,
        filter: query.filter,
      ),
      fetch: controller.exportPages(),
      idOf: (m) => m.id.isEmpty ? null : m.id,
      table: (rows, _) => ExportTable(
        title: l10n.repInventoryReport,
        headers: [
          l10n.repColDate,
          l10n.repColProductName,
          l10n.repColProductCode,
          l10n.repColAction,
          l10n.repColOperation,
          l10n.repColQuantity,
          l10n.repColRemainingStock,
        ],
        rows: [
          for (final m in rows)
            [
              movementWhen(files, m),
              m.name,
              m.code,
              movementDirectionLabel(l10n, m.type),
              inventoryOperationLabel(l10n, m.operation),
              movementQuantityLabel(m),
              reportQuantityText(m.remaining, m.unit),
            ],
        ],
      ),
    ),
  );
}

/// "Export business loans": Ledger · Total loan · Paid loan · Remaining
/// loan, the amounts as money columns (numbers in Excel and CSV).
Future<void> exportBusinessLoans(
  BuildContext context,
  WidgetRef ref, {
  required BusinessLoansController controller,
  required ReportQuery<int> query,
  required int total,
  required int currentYear,
}) {
  final l10n = context.l10n;
  final year = query.filter;
  return showWhileSameBusiness(
    context,
    () => showReportExport<BusinessLoan>(
      context,
      ref,
      title: l10n.repExportBusinessLoans,
      subtitle: _subtitle(
        context,
        query,
        count: l10n.repCountLedgers(total),
        currentYear: currentYear,
        filter: year?.toString(),
      ),
      fetch: controller.exportPages(),
      idOf: (loan) => loan.id,
      table: (rows, _) => ExportTable(
        title: l10n.repBusinessLoans,
        headers: [
          l10n.repColLedger,
          l10n.repColTotalLoan,
          l10n.repColPaidLoan,
          l10n.repColRemainingLoan,
        ],
        moneyColumns: const {1, 2, 3},
        rows: [
          for (final loan in rows)
            [
              loan.ledgerName,
              loan.totalCredits,
              loan.totalDebits,
              loan.balance,
            ],
        ],
      ),
    ),
  );
}

/// "Export client loans": Client · Phone · Loans · Total loan (critic 7);
/// the Loans cell lists each loan as "RWF 9,500 · Sun 29/11/2026 · Jean
/// Niyonzima", joined with ", ", as the portal exports it.
Future<void> exportClientLoans(
  BuildContext context,
  WidgetRef ref, {
  required ClientLoansController controller,
  required ReportQuery<String> query,
  required int total,
  required int currentYear,
}) {
  final l10n = context.l10n;
  final files = _fileDates(l10n);
  final currency = ref.read(currencyCodeProvider);
  String loansText(ClientLoans client) => [
    for (final loan in client.loans)
      [
        formatMoney(loan.outstandingAmount, currency: currency),
        if (loan.voucherDate case final date?) files.day(date),
        ?loan.serverName,
      ].join(' · '),
  ].join(', ');

  return showWhileSameBusiness(
    context,
    () => showReportExport<ClientLoans>(
      context,
      ref,
      title: l10n.repExportClientLoans,
      subtitle: _subtitle(
        context,
        query,
        count: l10n.repCountClients(total),
        currentYear: currentYear,
        filter: query.filter,
      ),
      fetch: controller.exportPages(),
      idOf: (client) => client.clientId.isEmpty ? null : client.clientId,
      table: (rows, _) => ExportTable(
        title: l10n.titleClientLoans,
        headers: [
          l10n.repColClient,
          l10n.repColPhone,
          l10n.repColLoans,
          l10n.repColTotalLoan,
        ],
        moneyColumns: const {3},
        rows: [
          for (final client in rows)
            [
              client.clientName,
              client.clientPhone,
              loansText(client),
              client.outstanding,
            ],
        ],
      ),
    ),
  );
}
