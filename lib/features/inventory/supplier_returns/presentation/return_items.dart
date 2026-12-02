import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/quantity.dart';
import 'package:umo_bars_portal/core/widgets/controls/checkbox.dart';
import 'package:umo_bars_portal/core/widgets/controls/stepper.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/items_line.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/data/return_models.dart';

/// "2 pc": always with the unit, "pc" when the API names none.
String returnQuantityText(num quantity, String? unit) =>
    formatQuantity(quantity, unit: unit, alwaysUnit: true);

/// The row's items line: "1 pc × Absolut Vodka 1 L, 2 pc × … +3 more".
String returnItemsLine(AppLocalizations l10n, StockReturn ret) => itemsLine(
  l10n,
  ret.items.map(
    (i) => (quantity: i.quantity, unit: i.unit ?? 'pc', name: i.name),
  ),
);

/// The delete prompt's "1 pc Absolut Vodka 1 L, 2 pc Primus 72 cl".
String returnDeleteItems(StockReturn ret) => ret.items
    .map((i) => '${returnQuantityText(i.quantity, i.unit)} ${i.name}')
    .join(', ');

/// "Return for PUV-43", or "Supplier return" without a purchase number.
String returnTitle(AppLocalizations l10n, StockReturn ret) {
  final no = ret.referenceVoucherNo;
  return no == null ? l10n.returnsRowTitleFallback : l10n.returnsRowTitle(no);
}

/// A purchased line on New return: ticked to go back, then the return
/// quantity stepper (1 to what is still available). Half opacity and no
/// tick when nothing is left or it is a service.
class ReturnItemCard extends StatelessWidget {
  const ReturnItemCard({
    super.key,
    required this.item,
    required this.quantity,
    required this.currency,
    required this.onToggle,
    required this.onQuantity,
  });

  final ReturnableItem item;

  /// Null when not ticked.
  final int? quantity;
  final String currency;
  final ValueChanged<bool> onToggle;
  final ValueChanged<int> onQuantity;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final available = item.available <= 0 ? 0 : item.available;
    final q = quantity;
    return CheckCard(
      checked: q != null,
      enabled: item.returnable,
      title: item.name,
      lines: [
        l10n.returnCounts(
          formatQuantity(item.quantity),
          formatQuantity(item.returnedQuantity),
          formatQuantity(available),
        ),
        l10n.returnUnitPrice(formatMoney(item.unitPrice, currency: currency)),
      ],
      onChanged: onToggle,
      expanded: q == null
          ? null
          : Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Text(l10n.returnQuantity, style: UmoType.notice),
                ),
                UmoStepper(
                  value: q,
                  min: 1,
                  max: item.availableUnits,
                  onChanged: onQuantity,
                  valueLabel: l10n.returnQuantity,
                  decreaseLabel: l10n.fewerNameA11y(item.name),
                  increaseLabel: l10n.moreNameA11y(item.name),
                ),
              ],
            ),
    );
  }
}
