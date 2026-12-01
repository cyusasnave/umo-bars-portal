import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/export/export_fetch.dart';
import 'package:umo_bars_portal/core/export/export_sheet.dart';
import 'package:umo_bars_portal/core/export/export_table.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/features/orders/application/orders_lists.dart';
import 'package:umo_bars_portal/features/orders/data/orders_models.dart';
import 'package:umo_bars_portal/features/orders/data/orders_repository.dart';
import 'package:umo_bars_portal/features/orders/domain/order_labels.dart';
import 'package:umo_bars_portal/features/orders/domain/settlement.dart';

/// Exports [tab]'s current list (its `PagedState.query`: period, search and,
/// on Closed, the filters) through the export sheet: "Export bills",
/// "Today · Sat 28/11 · 6 bills", then PDF, Excel or CSV of every row, paged
/// in 200 at a time. Does nothing without EXPORT on /orders or while the
/// list has no rows (the button is hidden then).
///
/// Pass the Export button's context: the iPad share popover points at it.
///
/// Columns (portal parity, critic 50 and owner decision 3):
/// - Open: No, Date (+ " Earlier day"), Tab, Items, Total Amount, Server;
/// - Paid: No, Date (+ " Earlier day"), Tab, Items, Payment mode, Amount
///   handed over, Declared, Server;
/// - Closed: No (+ " Credit", " Returned" / " Partially returned"), Date,
///   Tab, Payment Mode, Items sold, Total Amount, Server.
Future<void> exportOrders(
  BuildContext context,
  WidgetRef ref,
  OrdersTab tab,
) async {
  if (ref.read(allowsProvider(OrdersGates.export)) != true) return;
  final state = switch (tab) {
    OrdersTab.open => ref.read(openOrdersProvider),
    OrdersTab.paid => ref.read(paidOrdersProvider),
    OrdersTab.closed => ref.read(closedSalesProvider),
  };
  if (state.page == null || state.isEmpty || state.dimmed) return;

  final l10n = context.l10n;
  final repo = ref.read(ordersRepositoryProvider);
  final today = ref.read(businessDateProvider);
  final query = state.query;

  final total = state.total;
  final f = UmoDateFormat(
    l10n,
    currentYear: today?.year ?? DateTime.now().year,
  );
  final period = query.period?.label(f) ?? '';
  final String? count = total == null
      ? null
      : switch (tab) {
          OrdersTab.open => l10n.ordersOpenTabCount(total),
          OrdersTab.paid => l10n.ordersBillCount(total),
          OrdersTab.closed => l10n.ordersSaleCount(total),
        };
  final subtitle = period.isEmpty
      ? (count ?? '')
      : count == null
      ? period
      : l10n.ordersExportSubtitle(period, count);

  final String title = switch (tab) {
    OrdersTab.open => l10n.ordersExportOpenTitle,
    OrdersTab.paid => l10n.ordersExportPaidTitle,
    OrdersTab.closed => l10n.ordersExportClosedTitle,
  };

  await showExportSheet(
    context,
    title: title,
    subtitle: subtitle,
    build: (cancelToken) async {
      switch (tab) {
        case OrdersTab.open || OrdersTab.paid:
          final status = tab == OrdersTab.open
              ? DraftStatus.open
              : DraftStatus.billed;
          final drafts = await fetchAllPages<SaleDraft>(
            (page, size, cancel) => repo.drafts(
              status,
              query.draftParams(page: page, size: size),
              cancelToken: cancel,
            ),
            cancelToken: cancelToken,
            idOf: (draft) => draft.id.isEmpty ? null : draft.id,
          );
          return tab == OrdersTab.open
              ? _openTable(l10n, drafts, today)
              : _paidTable(l10n, drafts, today);
        case OrdersTab.closed:
          final sales = await fetchAllPages<Sale>(
            (page, size, cancel) => repo.sales(
              query.salesParams(page: page, size: size),
              cancelToken: cancel,
            ),
            cancelToken: cancelToken,
            idOf: (sale) => sale.id.isEmpty ? null : sale.id,
          );
          return _closedTable(l10n, sales);
      }
    },
  );
}

const _none = '-';

String _text(String? value) {
  final text = value?.trim() ?? '';
  return text.isEmpty ? _none : text;
}

/// The business date as the API sends it, with " Earlier day" for a night
/// before [today] (the portal's badge text).
String _draftDate(AppLocalizations l10n, SaleDraft draft, DateTime? today) {
  final date = draft.businessDate;
  if (date == null) return _none;
  final iso = isoDate(date);
  return isEarlier(date, today) ? '$iso ${l10n.ordersEarlierDay}' : iso;
}

String _draftItems(SaleDraft draft) => exportItemsCell([
  for (final item in draft.items)
    exportItemLine(
      quantity: item.quantity,
      unit: item.unit,
      name: _text(item.name),
      total: item.totalPrice,
    ),
]);

String _saleItems(Sale sale) => exportItemsCell([
  for (final item in sale.items)
    exportItemLine(
      quantity: item.quantity,
      unit: item.unit,
      name: _text(item.name),
      total: item.totalPrice,
    ),
]);

ExportTable _openTable(
  AppLocalizations l10n,
  List<SaleDraft> drafts,
  DateTime? today,
) => ExportTable(
  title: l10n.ordersExportFileOpen,
  headers: [
    l10n.exportColNo,
    l10n.exportColDate,
    l10n.exportColTab,
    l10n.exportColItems,
    l10n.exportColTotalAmount,
    l10n.exportColServer,
  ],
  moneyColumns: const {4},
  rows: [
    for (final draft in drafts)
      [
        _text(draft.referenceNo),
        _draftDate(l10n, draft, today),
        _text(draftName(draft)),
        _draftItems(draft),
        exportNumber(draft.totalAmount),
        _text(draft.creatorName),
      ],
  ],
);

/// The Paid list's segments once declared ("MoMo, Cash · Credit · + Loan
/// payment"), else "-".
String _paidModes(AppLocalizations l10n, Settlement s) {
  if (!s.declared) return _none;
  final parts = [
    if (s.methods.isNotEmpty) s.methods.join(', '),
    if (s.isCredit) l10n.ordersCredit,
    if (s.loan > 0) l10n.ordersPlusLoanPayment,
  ];
  return parts.isEmpty ? _none : parts.join(' · ');
}

ExportTable _paidTable(
  AppLocalizations l10n,
  List<SaleDraft> drafts,
  DateTime? today,
) => ExportTable(
  title: l10n.ordersExportFilePaid,
  headers: [
    l10n.exportColNo,
    l10n.exportColDate,
    l10n.exportColTab,
    l10n.exportColItems,
    l10n.exportColPaymentMode,
    l10n.exportColAmountHandedOver,
    l10n.exportColDeclared,
    l10n.exportColServer,
  ],
  moneyColumns: const {5},
  rows: [for (final draft in drafts) _paidRow(l10n, draft, today)],
);

List<Object?> _paidRow(
  AppLocalizations l10n,
  SaleDraft draft,
  DateTime? today,
) {
  final s = settlementOf(draft);
  return [
    _text(draft.referenceNo),
    _draftDate(l10n, draft, today),
    _text(draftName(draft)),
    _draftItems(draft),
    _paidModes(l10n, s),
    exportNumber(s.handedOver),
    declaredChip(draft).label(l10n),
    _text(draft.creatorName),
  ];
}

/// The sale number with the portal's badge text: " Credit", then
/// " Returned" or " Partially returned".
String _saleNo(AppLocalizations l10n, Sale sale) => [
  _text(sale.no),
  if (sale.isCredit) l10n.ordersCredit,
  ?switch (returnStateOf(sale)) {
    ReturnState.full => l10n.saleReturned,
    ReturnState.partial => l10n.salePartiallyReturned,
    null => null,
  },
].join(' ');

ExportTable _closedTable(AppLocalizations l10n, List<Sale> sales) =>
    ExportTable(
      title: l10n.ordersExportFileClosed,
      headers: [
        l10n.exportColNo,
        l10n.exportColDate,
        l10n.exportColTab,
        l10n.exportColPaymentMode,
        l10n.exportColItemsSold,
        l10n.exportColTotalAmount,
        l10n.exportColServer,
      ],
      moneyColumns: const {5},
      rows: [
        for (final sale in sales)
          [
            _saleNo(l10n, sale),
            sale.date == null ? _none : isoDate(sale.date!),
            _text(saleName(sale)),
            _text(sale.account),
            _saleItems(sale),
            exportNumber(sale.amount),
            _text(sale.creator),
          ],
      ],
    );
