import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/count_pill.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/stock_text.dart';
import 'package:umo_bars_portal/features/inventory/shared/presentation/open_bottle_counter.dart';

/// The product details' stock card (Products.dc.html, stock items only):
/// white card, padding 16, 10 apart:
/// - "In stock" (15/20 #52525B), or "In stock, by variant";
/// - the figure, 28/34 700 tabular (fixed and portion): "86 pc", "1 pc + 723
///   g", "No opening stock yet";
/// - portion products with weights and an open bottle: "The open bottle
///   should weigh 723 g on the scale." (whole grams, critic 2);
/// - portion products with stock: a hairline, "Can still be sold as" and the
///   grey count pills ("61 Shot");
/// - variable products: one line per variant (17/22, the quantity 600) with
///   its own Low / Out of stock chip;
/// - no opening stock: "Set its opening stock before you can buy or count
///   it."
///
/// Builds nothing for services and promotions.
class StockFigure extends StatelessWidget {
  const StockFigure({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    if (!p.isStockItem) return const SizedBox.shrink();
    final l10n = context.l10n;
    final variable = p.isVariable;
    final hintGrams = openBottleHintGrams(p);
    final canSell = canStillSellAs(p);
    final figure = stockText(l10n, p) ?? '';

    return UmoCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text(
            variable ? l10n.productInStockByVariant : l10n.productInStock,
            style: UmoType.meta,
          ),
          if (!variable)
            Text(
              figure,
              style: UmoType.heroAmount.copyWith(
                fontSize: 28,
                height: 34 / 28,
                letterSpacing: -0.02 * 28,
              ),
            ),
          if (hintGrams != null)
            InventoryHelpLine(
              text: l10n.productOpenBottleHint(formatCount(hintGrams)),
              icon: Symbols.scale_rounded,
            ),
          if (canSell.isNotEmpty)
            Container(
              padding: const EdgeInsets.only(top: 10),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: UmoColors.hairline)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Text(
                    l10n.productCanStillSell,
                    style: UmoType.hint.copyWith(
                      fontSize: 13,
                      height: 18 / 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  CountPillWrap(
                    pills: [
                      for (final c in canSell)
                        CountPill(count: c.count, name: c.name),
                    ],
                  ),
                ],
              ),
            ),
          if (variable)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final v in p.independentVariants)
                  _VariantStockLine(product: p, variant: v),
              ],
            ),
          if (p.missingOpening)
            InventoryHelpLine(
              text: l10n.productSetOpeningFirst,
              icon: Symbols.info_rounded,
            ),
        ],
      ),
    );
  }
}

class _VariantStockLine extends StatelessWidget {
  const _VariantStockLine({required this.product, required this.variant});

  final Product product;
  final ProductVariant variant;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final qty = formatStockQuantity(variant.stockQuantity, product.unit);
    final level = variant.hasOpeningStock == false
        ? StockLevel.noOpening
        : stockLevelOf(variant.stockQuantity);
    final chip = level.label(l10n);
    final style = UmoType.body.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      container: true,
      label: [variant.name, qty, ?chip].join(', '),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          spacing: 10,
          children: [
            Expanded(child: Text(variant.name, style: style)),
            Text(qty, style: style.copyWith(fontWeight: FontWeight.w600)),
            if (chip != null) StatusChip(label: chip, tone: level.tone),
          ],
        ),
      ),
    );
  }
}
