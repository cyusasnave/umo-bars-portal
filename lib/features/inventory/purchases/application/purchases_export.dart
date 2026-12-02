import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/export/export_fetch.dart';
import 'package:umo_bars_portal/core/export/export_sheet.dart';
import 'package:umo_bars_portal/core/export/export_table.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/features/inventory/purchases/application/purchases_lists.dart';
import 'package:umo_bars_portal/features/inventory/purchases/data/purchases_requests.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/purchase_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/returned_state.dart';

/// Exports the Purchases tab's current list (period, search, filters)
/// through the export sheet: "Export purchases", "5 purchases · This week"
/// (+ " · filtered"), then PDF, Excel or CSV of every row, paged in 200 at a
/// time. Does nothing without EXPORT or while the list has no rows.
///
/// Columns (portal): No (+ " Returned" / " Partially Returned"), Date,
/// Payment Mode, Supplier, Items purchased, Total Amount. File "Purchases".
Future<void> exportPurchases(BuildContext context, WidgetRef ref) async {
  if (ref.read(allowsProvider(InventoryGates.purchaseExport)) != true) return;
  final state = ref.read(purchasesListProvider);
  if (state.page == null || state.isEmpty || state.dimmed) return;

  final l10n = context.l10n;
  final repo = ref.read(purchasesRepositoryProvider);
  final today = ref.read(businessDateProvider);
  final query = state.query;
  final f = UmoDateFormat(
    l10n,
    currentYear: today?.year ?? DateTime.now().year,
  );
  final period = query.period;
  final subtitle = [
    if (state.total case final total?) l10n.purchasesCount(total),
    if (period != null) period.name(f) ?? period.span(f),
    if (!query.filters.isEmpty) l10n.purchasesExportFiltered,
  ].join(' · ');

  await showExportSheet(
    context,
    title: l10n.purchasesExportTitle,
    subtitle: subtitle,
    build: (cancelToken) async {
      final purchases = await fetchAllPages<Purchase>(
        (page, size, cancel) => repo.purchases(
          query.params(page: page, size: size),
          cancelToken: cancel,
        ),
        cancelToken: cancelToken,
        idOf: (p) => p.id.isEmpty ? null : p.id,
      );
      return _table(l10n, purchases);
    },
  );
}

const _none = '-';

String _text(String? value) {
  final text = value?.trim() ?? '';
  return text.isEmpty ? _none : text;
}

String _number(AppLocalizations l10n, Purchase p) => [
  _text(p.no),
  ?switch (purchaseReturnedState(p)) {
    ReturnedState.returned => l10n.exportReturnedTag,
    ReturnedState.partial => l10n.exportPartiallyReturnedTag,
    ReturnedState.none => null,
  },
].join(' ');

ExportTable _table(AppLocalizations l10n, List<Purchase> purchases) =>
    ExportTable(
      title: l10n.purchasesExportFile,
      headers: [
        l10n.exportColNo,
        l10n.exportColDate,
        l10n.exportColPaymentMode,
        l10n.exportColSupplier,
        l10n.exportColItemsPurchased,
        l10n.exportColTotalAmount,
      ],
      moneyColumns: const {5},
      rows: [
        for (final p in purchases)
          [
            _number(l10n, p),
            p.date == null ? _none : isoDate(p.date!),
            _text(p.account),
            _text(p.partyName),
            exportItemsCell([
              for (final item in p.items)
                exportItemLine(
                  quantity: item.quantity,
                  unit: item.unit,
                  name: _text(item.name),
                  total: item.totalPrice,
                ),
            ]),
            exportNumber(p.amount),
          ],
      ],
    );
