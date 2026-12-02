import 'package:flutter/widgets.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/features/inventory/product_form/application/product_form_controller.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/product_selection.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/stock_text.dart';
import 'package:umo_bars_portal/features/inventory/shared/presentation/product_selection_picker.dart';

/// "Add a product" for a promotion: the shared picker over the combo items,
/// one row per variant ("Chips · Large"), the items already in the
/// promotion dimmed "Added", out-of-stock stock items and made-to-order
/// products not for sale dimmed. Null when dismissed.
Future<SelectedProduct?> pickPromotionItem(
  BuildContext context, {
  required Set<String> exclude,
}) => showProductSelectionPicker(
  context,
  purpose: ProductPickerPurpose.promotion,
  exclude: exclude,
);

/// A promotion item as its row shows it, from the combo items when the
/// product is still among them.
class PromotionItemView {
  const PromotionItemView({required this.name, this.sub, this.max});

  /// "Primus 72 cl", "Chips · Large".
  final String name;

  /// "Bar · stock: 86 pc" / "Kitchen · made to order"; null when the
  /// product is gone from the combo items (or they haven't loaded).
  final String? sub;

  /// A stock item's quantity cap (its stock, whole); null for made to order.
  final int? max;

  static PromotionItemView of(
    AppLocalizations l10n,
    PromotionLine line,
    Map<String, Product>? comboItems,
  ) {
    final product = comboItems?[line.productId];
    if (product == null) return PromotionItemView(name: line.fallbackName);
    ProductVariant? variant;
    final variantId = line.variantId;
    if (variantId != null) {
      for (final v in product.variants) {
        if (v.id == variantId) variant = v;
      }
      if (variant == null) return PromotionItemView(name: line.fallbackName);
    }
    final name = variant == null
        ? product.name
        : l10n.variantLineName(product.name, variant.name);
    final category = product.category ?? '';
    if (product.kind != ProductKind.stockItem) {
      return PromotionItemView(
        name: name,
        sub: l10n.pfItemMadeToOrderSub(category),
      );
    }
    final stock = (variant?.stockQuantity ?? product.stockQuantity ?? 0)
        .floor();
    return PromotionItemView(
      name: name,
      sub: l10n.pfItemStockSub(
        category,
        pickerStockText(l10n, product, variant),
      ),
      max: stock < 1 ? 1 : stock,
    );
  }
}
