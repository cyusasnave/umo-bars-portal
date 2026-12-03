import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/features/reports/charged/application/charged_lists.dart';
import 'package:umo_bars_portal/features/reports/shared/data/loan_charges_data.dart';
import 'package:umo_bars_portal/features/reports/shared/data/reports_repository.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_export.dart';

/// Export charged loans: the current tab's query (period, server, search)
/// as PDF, Excel or CSV, built on the phone. The portal's columns without
/// Actions: Date charged (yyyy-MM-dd as sent), Client, Employee, Sale
/// ("{sale label} · {sale date}"), Amount charged (money). Titled and named
/// "Charged loans". Call it with the Export button's context; the caller
/// checks EXPORT and rows > 0.
Future<void> exportChargedLoans(
  BuildContext context,
  WidgetRef ref,
  ChargedQuery query,
) {
  final l10n = context.l10n;
  final repository = ref.read(reportsRepositoryProvider);
  return showReportExport<LoanCharge>(
    context,
    ref,
    title: l10n.repExportChargedLoans,
    fetch: (page, size, cancelToken) =>
        fetchCharges(repository, query, page: page, size: size)(cancelToken),
    idOf: (charge) => charge.id.isEmpty ? null : charge.id,
    table: (rows, format) => ExportTable(
      title: l10n.repChargedLoans,
      headers: [
        l10n.repColDateCharged,
        l10n.repColClient,
        l10n.repColEmployee,
        l10n.repColSale,
        l10n.repColAmountCharged,
      ],
      moneyColumns: const {4},
      rows: [
        for (final c in rows)
          [
            if (c.businessDate case final day?) isoDate(day) else null,
            c.clientName,
            c.employeeName,
            [
              c.saleLabel,
              if (c.voucherDate case final day?) isoDate(day),
            ].join(' · '),
            exportNumber(c.amount),
          ],
      ],
    ),
  );
}
