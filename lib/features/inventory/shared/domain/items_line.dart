import 'package:umo_bars_portal/core/l10n/generated/app_localizations.dart';
import 'package:umo_bars_portal/core/utils/quantity.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/purchase_models.dart';

/// One line of an items summary.
typedef ItemsLineEntry = ({num quantity, String? unit, String name});

/// "48 pc", or the bare figure when the line has no unit (up to 3 decimals,
/// whole quantities without any).
String itemQuantityText(num quantity, String? unit) {
  final u = unit?.trim() ?? '';
  final figure = formatQuantity(quantity);
  return u.isEmpty ? figure : '$figure $u';
}

/// The rows' items line (portal and Canvas 4): the first [shown] lines as
/// "48 pc × Primus 72 cl" joined by ", ", then " +N more". Empty without
/// lines.
String itemsLine(
  AppLocalizations l10n,
  Iterable<ItemsLineEntry> entries, {
  int shown = 2,
}) {
  final all = entries.toList(growable: false);
  if (all.isEmpty) return '';
  final head = all
      .take(shown)
      .map((e) => l10n.itemsLine(itemQuantityText(e.quantity, e.unit), e.name))
      .join(', ');
  final more = all.length - shown;
  return more > 0 ? '$head ${l10n.itemsMore(more)}' : head;
}

/// A purchase row's items line, with the API's line names.
String purchaseItemsLine(AppLocalizations l10n, Purchase purchase) => itemsLine(
  l10n,
  purchase.items.map((i) => (quantity: i.quantity, unit: i.unit, name: i.name)),
);

/// A pending purchase row's items line (variantName, else productName).
String draftItemsLine(AppLocalizations l10n, PurchaseDraft draft) => itemsLine(
  l10n,
  draft.items.map(
    (i) => (quantity: i.quantity, unit: i.unit, name: i.displayName),
  ),
);
