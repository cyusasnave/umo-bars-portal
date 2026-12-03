import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/export/export_fetch.dart';
import 'package:umo_bars_portal/core/export/export_sheet.dart';
import 'package:umo_bars_portal/core/export/export_table.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/features/staff/customers/application/customers_controller.dart';
import 'package:umo_bars_portal/features/staff/customers/domain/customer_text.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_requests.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/owner_rows.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_text.dart';

/// "Export customers" with the shared sheet (PDF, Excel, CSV): every record
/// matching the list's search and filters (100 a page), grouped by owner as
/// the list is, one line per record so each balance keeps its currency.
/// Call it with the Export button's context.
Future<void> exportCustomers(BuildContext button, WidgetRef ref) {
  final l10n = button.l10n;
  final state = ref.read(staffCustomersListProvider);
  final query = state.query;
  final complete = !state.dimmed && state.page != null && !state.hasMore;
  final count = complete
      ? l10n.staffCustomersCount(customerRowsOf(state.items).length)
      : l10n.staffRecordsCount(state.total ?? state.items.length);
  final subtitle = [
    count,
    if (query.status case final status?) enumLabel(status),
    ?query.currency,
  ].join(' · ');
  final repo = ref.read(staffSubscriptionRepositoryProvider);

  return showExportSheet(
    button,
    title: l10n.staffCustomersExport,
    subtitle: subtitle,
    build: (cancel) async {
      final records = await fetchAllPages(
        (page, size, cancelToken) => repo.customers(
          query.listQuery(page: page, size: size),
          cancelToken: cancelToken,
        ),
        cancelToken: cancel,
        size: 100,
        idOf: (r) => r.id,
      );
      return ExportTable(
        title: l10n.tabCustomers,
        headers: [
          l10n.staffCustomersColName,
          l10n.staffCustomersColCode,
          l10n.staffCustomerAccountId,
          l10n.staffCustomerCurrency,
          l10n.staffCustomerBalance,
          l10n.staffCustomersColCreditLimit,
          l10n.staffCustomersColNote,
          l10n.staffCustomersColStatus,
        ],
        rows: [
          for (final owner in groupCustomers(records))
            for (final r in _byCode(owner))
              [
                owner.codesLabel,
                r.customerCode,
                r.accountId,
                r.currency,
                customerMoney(r.accountBalance, r.currency),
                if (r.creditLimit case final limit?)
                  customerMoney(limit, r.currency)
                else
                  null,
                r.notes,
                enumLabel(r.accountStatus),
              ],
        ],
      );
    },
  );
}

List<CustomerRecord> _byCode(OwnerRow owner) =>
    [...owner.records]
      ..sort((a, b) => a.customerCode.compareTo(b.customerCode));
