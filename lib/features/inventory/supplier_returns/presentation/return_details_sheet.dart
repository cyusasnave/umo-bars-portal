import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/data/return_models.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/presentation/delete_return.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/presentation/return_items.dart';

enum _Step { details, delete }

/// Details sheet → Delete return (passcode), one sheet at a time; Cancel on
/// the passcode brings the details back. A business switch closes whatever
/// is open. True when the return was deleted (its row should leave).
Future<bool> runReturnFlow(
  BuildContext context,
  WidgetRef ref,
  StockReturn ret,
) async {
  final businessId = ref.read(activeBusinessIdProvider);
  final deleted = await runSheetFlow<_Step, bool>(
    context,
    initial: _Step.details,
    step: (step) async {
      if (!context.mounted ||
          ref.read(activeBusinessIdProvider) != businessId) {
        return const SheetStep.done();
      }
      switch (step) {
        case _Step.details:
          final delete = await showWhileSameBusiness(
            context,
            () => showReturnDetailsSheet(context, ret),
          );
          return delete == true
              ? const SheetStep.next(_Step.delete)
              : const SheetStep.done();
        case _Step.delete:
          final result = await showWhileSameBusiness(
            context,
            () => confirmDeleteReturn(context, ref, ret),
          );
          return result == true
              ? const SheetStep.done(true)
              : const SheetStep.next(_Step.details);
      }
    },
  );
  return deleted == true;
}

/// The grey details sheet, from the row (no extra read): Date, Reference
/// purchase no., Total return amount, Notes ("None"), Creator (when known),
/// the RETURN ITEMS card and Delete return (DELETE). True on Delete.
Future<bool?> showReturnDetailsSheet(BuildContext context, StockReturn ret) =>
    showUmoSheet<bool>(
      context,
      title: returnTitle(context.l10n, ret),
      semanticLabel: context.l10n.returnDetailsA11y,
      grey: true,
      child: ReturnDetails(ret: ret),
    );

class ReturnDetails extends ConsumerWidget {
  const ReturnDetails({super.key, required this.ret});

  final StockReturn ret;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final currency = ref.watch(currencyCodeProvider);
    final year = ref.watch(businessDateProvider)?.year ?? DateTime.now().year;
    final f = UmoDateFormat(l10n, currentYear: year);
    final canDelete =
        ref.watch(allowsProvider(InventoryGates.supplierReturnDelete)) == true;
    final notes = ret.notes;
    final creator = ret.requestedByFullName;
    final no = ret.referenceVoucherNo;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            DetailCard(
              children: [
                KeyValueRow(
                  label: l10n.returnDetailDate,
                  value: ret.date == null ? l10n.valueNone : f.day(ret.date!),
                ),
                KeyValueRow(
                  label: l10n.returnDetailReference,
                  value: no ?? l10n.valueNone,
                  valueColor: no == null ? UmoColors.textTertiary : null,
                ),
                KeyValueRow(
                  label: l10n.returnDetailTotal,
                  value: formatMoney(ret.total, currency: currency),
                ),
                KeyValueRow(
                  label: l10n.returnDetailNotes,
                  value: notes ?? l10n.valueNone,
                  valueColor: notes == null ? UmoColors.textTertiary : null,
                ),
                if (creator != null)
                  KeyValueRow(label: l10n.returnDetailCreator, value: creator),
              ],
            ),
            if (ret.items.isNotEmpty)
              DetailSection(
                title: l10n.returnDetailItems,
                child: DetailCard(
                  children: [
                    for (final item in ret.items)
                      LineItemRow(
                        name: item.name,
                        hint: l10n.quantityTimesPrice(
                          returnQuantityText(item.quantity, item.unit),
                          formatMoney(item.unitPrice, currency: currency),
                        ),
                        amount: formatMoney(item.lineTotal, currency: currency),
                      ),
                  ],
                ),
              ),
          ],
        ),
        if (canDelete)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: UmoDestructiveLink(
              icon: Symbols.delete_rounded,
              label: l10n.returnDelete,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ),
      ],
    );
  }
}
