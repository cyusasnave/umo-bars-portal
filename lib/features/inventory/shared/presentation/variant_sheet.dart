import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/text.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/picker_sheet.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/product_selection.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/stock_text.dart';

/// The variant step after a variable product (PurchaseForm "pick a
/// variant"): the white picker titled with the product's name, "Search
/// variants", one tall row per variant with opening stock (independent
/// ones; a portion product never gets here). Sub lines: "Unit cost RWF 1,400
/// · has opening stock" for purchases, "In stock 30 pc" otherwise. Variants
/// whose key is in [exclude] are dimmed with "Added"; removals leave out
/// variants without stock.
///
/// Open it only once the product picker has closed (one sheet at a time).
/// Returns the pick, or null when dismissed.
Future<SelectedProduct?> showVariantSheet(
  BuildContext context, {
  required Product product,
  required ProductPickerPurpose purpose,
  Set<String> exclude = const {},
}) async {
  final l10n = context.l10n;
  final currency = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(currencyCodeProvider);
  final variants = product.pickableVariants;

  final picked = await showPickerSheet<ProductVariant>(
    context,
    title: product.name,
    searchPlaceholder: l10n.searchVariants,
    loadAll: (_) async => purpose == ProductPickerPurpose.removal
        ? variants.where((v) => (v.stockQuantity ?? 0) > 0).toList()
        : variants,
    matches: (v, query) => matchesSearch(query, [v.name, v.code]),
    titleOf: (v) => v.name,
    subtitleOf: (v) => purpose == ProductPickerPurpose.purchase
        ? l10n.variantRowSub(formatMoney(v.unitCost ?? 0, currency: currency))
        : l10n.inStockValue(pickerStockText(l10n, product, v)),
    idOf: (v) => v.id,
    disabledChipOf: (v) {
      if (exclude.contains(selectionKey(product.id, v.id))) {
        return (label: l10n.pickerAdded, tone: ChipTone.neutral);
      }
      return null;
    },
    noResults: l10n.ordersProductNoMatch,
    rowSize: PickerRowSize.tall,
  );
  return picked == null ? null : SelectedProduct(product, picked);
}
