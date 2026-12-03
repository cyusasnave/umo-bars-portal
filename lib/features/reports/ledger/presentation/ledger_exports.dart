import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/export/export_sheet.dart';
import 'package:umo_bars_portal/core/export/export_table.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/widgets/pdf_preview/pdf_download.dart';
import 'package:umo_bars_portal/features/reports/ledger/application/ledger_query.dart';
import 'package:umo_bars_portal/features/reports/ledger/data/ledger_data.dart';
import 'package:umo_bars_portal/features/reports/ledger/data/ledger_pdf_request.dart';
import 'package:umo_bars_portal/features/reports/shared/data/reports_repository.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_export.dart';

/// "Export general ledger" (no subtitle, as drawn): PDF, Excel or CSV of
/// every ledger for [query], read 200 at a time and kept once per
/// `ledger_id`. Columns Ledger ("015 - Bank of Kigali"), Total debits,
/// Total credits, Balance: the API's strings in the PDF, numbers in Excel
/// and CSV. Call it with the Export button's context.
Future<void> exportGeneralLedger(
  BuildContext context,
  WidgetRef ref, {
  required LedgerQuery query,
}) {
  final l10n = context.l10n;
  final repo = ref.read(reportsRepositoryProvider);
  final currency = ref.read(currencyCodeProvider);
  return showReportExport<LedgerRow>(
    context,
    ref,
    title: l10n.repExportGeneralLedger,
    fetch: (page, size, cancel) => repo.generalLedger(
      query.params(page: page, size: size),
      cancelToken: cancel,
    ),
    idOf: (row) => row.id.isEmpty ? null : row.id,
    table: (rows, format) => ExportTable(
      title: l10n.repGeneralLedger,
      headers: [
        l10n.repColLedger,
        l10n.repTotalDebits,
        l10n.repTotalCredits,
        l10n.repColBalance,
      ],
      rows: [
        for (final row in rows)
          [
            row.exportLabel,
            apiMoneyCell(row.totalDebits, format, currency: currency),
            apiMoneyCell(row.totalCredits, format, currency: currency),
            apiMoneyCell(row.balance, format, currency: currency),
          ],
      ],
    ),
  );
}

/// "Export transactions": the server's PDF only (critic 43, 48). The
/// server makes it for [query] (its search, period, year and category) and
/// answers with a file URL; the app downloads it without the token and
/// shares it as "Transactions for {ledger}.pdf". "Creating PDF…" on the
/// button meanwhile. A server failure reads "Couldn't create the PDF. Try
/// again." (never the server's doubled message); a failed download, the
/// kit's notice. Closing the sheet cancels both calls.
Future<void> exportLedgerTransactions(
  BuildContext context,
  WidgetRef ref, {
  required String ledgerId,
  required String? ledgerName,
  required LedgerQuery query,
}) {
  final l10n = context.l10n;
  final repo = ref.read(reportsRepositoryProvider);
  final dio = ref.read(pdfHttpProvider);
  final name = ledgerName?.trim() ?? '';
  final title = name.isEmpty
      ? l10n.repTransactions
      : l10n.repTransactionsFile(name);
  return showExportSheet(
    context,
    title: l10n.repExportTransactions,
    formats: const [ExportFormat.pdf],
    preparingLabel: l10n.repCreatingPdf,
    failureLead: (error) => error is LedgerPdfFailed ? l10n.repPdfFailed : null,
    buildFile: (cancel, format) async {
      final String url;
      try {
        final made = await repo.get(
          () => LedgerPdfRequest(ledgerId, query.params(), cancelToken: cancel),
        );
        if (made == null) throw const LedgerPdfFailed();
        url = made;
      } catch (error) {
        if (cancel.isCancelled || isOfflineError(error)) rethrow;
        throw const LedgerPdfFailed();
      }
      final bytes = await downloadLedgerPdf(dio, url, cancelToken: cancel);
      return ExportFile(title: title, format: ExportFormat.pdf, bytes: bytes);
    },
  );
}
