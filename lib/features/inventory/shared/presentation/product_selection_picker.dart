import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/text.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/picker_sheet.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/product_selection.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/scan_match.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/stock_text.dart';
import 'package:umo_bars_portal/features/inventory/shared/presentation/variant_sheet.dart';

/// The "Add product" / "Add a product" picker of the purchase, stock
/// adjustment, removal and product forms (Canvas 4 PurchaseForm and
/// ProductForm sheets): the white picker with "Search name or code" (or
/// "Search products"), tall rows "Primus 72 cl" over a [purpose] sub line,
/// searched on the phone.
///
/// - Source: [productSelectionProvider], or [comboItemsProvider] for
///   [ProductPickerPurpose.promotion]. Keep it watched while the form is
///   open so it is read once per opening; the picker holds it only while it
///   shows otherwise.
/// - A variable product opens [showVariantSheet] next, once this sheet has
///   closed (never stacked); promotions list each variant as its own row
///   ("Chips · Large") instead. A portion product is one row, picked in
///   bottles.
/// - Rows whose key ([SelectedProduct.key]) is in [exclude] are dimmed with
///   "Added" (a variable product once all its variants are in). Removals
///   leave out what has no stock; promotions dim it ("Out of stock") and a
///   made-to-order product not for sale ("Not for sale").
/// - [onScan] (the barcode scanner, returning the raw code) adds a "Scan"
///   button under the rows that runs [pickProductByScan].
///
/// Returns the pick, or null when dismissed.
Future<SelectedProduct?> showProductSelectionPicker(
  BuildContext context, {
  required ProductPickerPurpose purpose,
  Set<String> exclude = const {},
  Future<String?> Function()? onScan,
}) async {
  final l10n = context.l10n;
  final container = ProviderScope.containerOf(context, listen: false);
  final currency = container.read(currencyCodeProvider);
  final source = purpose.usesComboItems
      ? comboItemsProvider
      : productSelectionProvider;
  final hold = container.listen(source, (_, _) {});
  try {
    final picked = await showPickerSheet<SelectedProduct>(
      context,
      title: purpose.usesComboItems
          ? l10n.pickerAddProductTitle
          : l10n.addProduct,
      searchPlaceholder: purpose.usesComboItems
          ? l10n.pickerSearchProducts
          : l10n.searchNameOrCode,
      loadAll: (_) async {
        if (container.read(source).hasError) container.invalidate(source);
        final products = await container.read(source.future);
        return _rows(products, purpose);
      },
      matches: (row, query) => matchesSearch(query, [
        row.label(l10n),
        row.product.code,
        row.variant?.code,
      ]),
      titleOf: (row) => row.label(l10n),
      subtitleOf: (row) => _subtitle(l10n, row, purpose, currency),
      idOf: (row) => row.key,
      disabledChipOf: (row) => _disabledChip(l10n, row, purpose, exclude),
      opensMore: (row) => _opensVariants(row, purpose),
      noResults: l10n.ordersProductNoMatch,
      emptyTitle: purpose == ProductPickerPurpose.removal
          ? l10n.pickerNoStockedProducts
          : l10n.pickerNoProductsToAdd,
      loadingLabel: l10n.productsLoadingA11y,
      rowSize: PickerRowSize.tall,
      footerAction: onScan == null || purpose.usesComboItems
          ? null
          : (
              label: l10n.scan,
              icon: Symbols.barcode_scanner_rounded,
              onTap: () => pickProductByScan(
                context,
                scan: onScan,
                purpose: purpose,
                exclude: exclude,
              ),
            ),
    );
    if (picked == null || !_opensVariants(picked, purpose)) return picked;
    await umoSheetsClosed();
    if (!context.mounted) return null;
    return await showVariantSheet(
      context,
      product: picked.product,
      purpose: purpose,
      exclude: exclude,
    );
  } finally {
    hold.close();
  }
}

/// Scan to add (the purchase form's "Scan"): runs [scan] (the barcode
/// scanner, returning the raw code), then matches the code against the
/// product selection ([matchScan]: product codes, then variant codes, never
/// barcode URLs). No match, or a product without opening stock: the toast
/// "No product with code “…”." and null. A variable product's own code opens
/// [showVariantSheet]; a portion variant's code gives the product itself.
///
/// The pick is returned even when its key is in [exclude]: the form toasts
/// "{name} is already on this purchase." and scrolls to the line.
Future<SelectedProduct?> pickProductByScan(
  BuildContext context, {
  required Future<String?> Function() scan,
  ProductPickerPurpose purpose = ProductPickerPurpose.purchase,
  Set<String> exclude = const {},
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final hold = container.listen(productSelectionProvider, (_, _) {});
  try {
    final code = (await scan())?.trim() ?? '';
    if (code.isEmpty || !context.mounted) return null;
    final l10n = context.l10n;
    List<Product> products;
    try {
      if (container.read(productSelectionProvider).hasError) {
        container.invalidate(productSelectionProvider);
      }
      products = await container.read(productSelectionProvider.future);
    } catch (_) {
      if (context.mounted) {
        showUmoToast(context, l10n.filterOptionsLoadFailed, error: true);
      }
      return null;
    }
    if (!context.mounted) return null;
    final match = matchScan(code, products);
    if (match == null) {
      showUmoToast(context, l10n.scanNoMatch(code), error: true);
      return null;
    }
    final product = match.product;
    final variant = match.variant;
    if (product.isPortion || variant != null && variant.isDerived) {
      return SelectedProduct(product);
    }
    if (variant != null) return SelectedProduct(product, variant);
    if (product.pickableVariants.isEmpty) return SelectedProduct(product);
    await umoSheetsClosed();
    if (!context.mounted) return null;
    return await showVariantSheet(
      context,
      product: product,
      purpose: purpose,
      exclude: exclude,
    );
  } finally {
    hold.close();
  }
}

List<SelectedProduct> _rows(List<Product> products, ProductPickerPurpose p) {
  final rows = <SelectedProduct>[];
  for (final product in products) {
    if (product.kind == ProductKind.promotion) continue;
    final variants = product.pickableVariants;
    if (!product.isPortion && product.variants.isNotEmpty && variants.isEmpty) {
      continue;
    }
    if (p == ProductPickerPurpose.removal && !_hasStock(product)) continue;
    if (p.usesComboItems && variants.isNotEmpty) {
      rows.addAll(variants.map((v) => SelectedProduct(product, v)));
    } else {
      rows.add(SelectedProduct(product));
    }
  }
  return rows;
}

bool _hasStock(Product p) {
  final variants = p.pickableVariants;
  if (variants.isNotEmpty) {
    return variants.any((v) => (v.stockQuantity ?? 0) > 0);
  }
  return SelectedProduct(p).stockQuantity > 0;
}

bool _opensVariants(SelectedProduct row, ProductPickerPurpose purpose) =>
    !purpose.usesComboItems &&
    row.variant == null &&
    row.product.pickableVariants.isNotEmpty;

String _subtitle(
  AppLocalizations l10n,
  SelectedProduct row,
  ProductPickerPurpose purpose,
  String currency,
) {
  final p = row.product;
  final category = p.category ?? '';
  if (purpose.usesComboItems) {
    return p.kind == ProductKind.madeToOrder
        ? l10n.pfItemMadeToOrderSub(category)
        : l10n.pfItemStockSub(category, pickerStockText(l10n, p, row.variant));
  }
  if (_opensVariants(row, purpose)) {
    return l10n.productRowVariants(category, p.pickableVariants.length);
  }
  return purpose == ProductPickerPurpose.purchase
      ? l10n.productRowUnitCost(
          category,
          formatMoney(row.currentUnitCost, currency: currency),
        )
      : l10n.productRowInStock(category, pickerStockText(l10n, p));
}

PickerRowChip? _disabledChip(
  AppLocalizations l10n,
  SelectedProduct row,
  ProductPickerPurpose purpose,
  Set<String> exclude,
) {
  final p = row.product;
  final opens = _opensVariants(row, purpose);
  final added = opens
      ? p.pickableVariants.every(
          (v) => exclude.contains(selectionKey(p.id, v.id)),
        )
      : exclude.contains(row.key);
  if (added) return (label: l10n.pickerAdded, tone: ChipTone.neutral);

  if (purpose.usesComboItems && p.isStockItem && row.stockQuantity <= 0) {
    return (label: l10n.productsChipOut, tone: ChipTone.danger);
  }
  if (purpose.usesComboItems &&
      p.kind == ProductKind.madeToOrder &&
      !p.isForSale) {
    return (label: l10n.productsChipNotForSale, tone: ChipTone.muted);
  }
  return null;
}
