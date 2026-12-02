import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/quantity.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_page.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/portion_sizes.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/stock_text.dart';
import 'package:umo_bars_portal/features/inventory/shared/presentation/stock_figure.dart';

/// The header's meta line: "Bar · Stock item · Portion pricing", "Bar ·
/// Promotion" (no pricing for promotions; a missing category left out).
String productDetailMeta(AppLocalizations l10n, Product p) => [
  ?p.category,
  p.kind.label(l10n),
  if (p.kind != ProductKind.promotion) p.pricing.label(l10n),
].join(' · ');

/// The header's chips: For sale (green) or Not for sale (grey), then at
/// most one stock chip by the server's rule on the product's stock.
class ProductHeaderChips extends StatelessWidget {
  const ProductHeaderChips({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final level = product.stockLevel;
    final levelLabel = level.label(l10n);
    final chips = [
      product.isForSale
          ? StatusChip(label: l10n.productsForSale, tone: ChipTone.successSoft)
          : StatusChip(
              label: l10n.productsChipNotForSale,
              tone: ChipTone.muted,
            ),
      if (levelLabel != null) StatusChip(label: levelLabel, tone: level.tone),
    ];
    final key = ValueKey((product.isForSale, level));
    return AnimatedSwitcher(
      duration: UmoMotion.reduced(context) ? Duration.zero : UmoMotion.select,
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.topStart,
        children: [...previous, ?current],
      ),
      child: Align(
        key: key,
        alignment: AlignmentDirectional.centerStart,
        child: Wrap(spacing: 6, runSpacing: 6, children: chips),
      ),
    );
  }
}

/// "Made to order, so it isn't counted in stock." with the restaurant tile.
class MadeToOrderCard extends StatelessWidget {
  const MadeToOrderCard({super.key});

  @override
  Widget build(BuildContext context) {
    return UmoCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        spacing: 12,
        children: [
          const RowIcon.tile(Symbols.restaurant_rounded),
          Expanded(
            child: Text(
              context.l10n.productMadeToOrderNote,
              style: UmoType.meta,
            ),
          ),
        ],
      ),
    );
  }
}

/// Every block under the header, 20 pt apart: the stock card (stock items)
/// or the made-to-order card, the prices, the promotion's items, the bottle
/// and the details.
List<Widget> productDetailBlocks(
  BuildContext context,
  Product p, {
  required String currency,
  required List<PortionSize> portionSizes,
}) {
  final l10n = context.l10n;
  return [
    if (p.isStockItem) StockFigure(product: p),
    if (p.kind == ProductKind.madeToOrder) const MadeToOrderCard(),
    _prices(l10n, p, currency: currency, portionSizes: portionSizes),
    if (p.kind == ProductKind.promotion && p.combos.isNotEmpty)
      DetailSection(
        title: l10n.productInThisPromotion,
        child: DetailCard(
          children: [
            for (final item in p.combos)
              LineItemRow(
                name: item.name,
                hint: _itemHint(l10n, item),
                amount: l10n.productItemTimes(formatQuantity(item.quantity)),
              ),
          ],
        ),
      ),
    ?_bottle(l10n, p),
    DetailSection(
      title: l10n.productDetails,
      child: DetailCard(
        children: [
          KeyValueRow(
            label: p.kind == ProductKind.promotion
                ? l10n.productShowsOnPosUnder
                : l10n.productCategory,
            value: p.category ?? l10n.valueNone,
          ),
          if (p.code case final code?)
            KeyValueRow(label: l10n.productCode, value: code),
          if (p.isStockItem)
            KeyValueRow(label: l10n.productUnit, value: p.unit),
          KeyValueRow(
            label: l10n.productDescription,
            value: p.description ?? l10n.valueNone,
          ),
        ],
      ),
    ),
  ];
}

/// "86 pc in stock" for a stock item, "Made to order" for a service; none
/// for a promotion item whose product is gone (critic 44).
String? _itemHint(AppLocalizations l10n, ProductComboItem item) =>
    switch (item.type) {
      ProductType.standard when item.stockQuantity != null =>
        l10n.productItemInStock(
          formatStockQuantity(item.stockQuantity, item.unit ?? 'pc'),
        ),
      ProductType.service => l10n.productKindMadeToOrder,
      _ => null,
    };

final _perBottle = NumberFormat('#,##0.##', 'en');

String _money(AppLocalizations l10n, num? amount, String currency) =>
    amount == null ? l10n.valueNone : formatMoney(amount, currency: currency);

Widget _prices(
  AppLocalizations l10n,
  Product p, {
  required String currency,
  required List<PortionSize> portionSizes,
}) {
  final showCost = p.isStockItem && !p.missingOpening && p.unitCost != null;
  if (p.kind == ProductKind.promotion) {
    return DetailSection(
      title: l10n.productPrice,
      child: DetailCard(
        children: [
          KeyValueRow(
            label: l10n.productPromotionPrice,
            value: _money(l10n, p.unitPrice, currency),
            strongValue: true,
          ),
        ],
      ),
    );
  }
  switch (p.pricing) {
    case ProductPricing.fixed:
      return DetailSection(
        title: l10n.productPrice,
        child: DetailCard(
          children: [
            KeyValueRow(
              label: l10n.productUnitPrice,
              value: _money(l10n, p.unitPrice, currency),
              strongValue: true,
            ),
            if (showCost)
              KeyValueRow(
                label: l10n.productUnitCost,
                labelHint: l10n.productUnitCostHint(p.unit),
                value: _money(l10n, p.unitCost, currency),
                strongValue: true,
              ),
          ],
        ),
      );
    case ProductPricing.variable:
      return DetailSection(
        title: l10n.productVariantsAndPrices,
        child: DetailCard(
          children: [
            for (final v in p.variants)
              KeyValueRow(
                label: v.name,
                labelHint: (v.unitCost ?? 0) > 0
                    ? l10n.productVariantCostHint(
                        formatMoney(v.unitCost, currency: currency),
                      )
                    : null,
                value: _money(l10n, v.unitPrice, currency),
                strongValue: true,
              ),
          ],
        ),
      );
    case ProductPricing.portion:
      return DetailSection(
        title: l10n.productPortionsAndPrices,
        child: DetailCard(
          children: [
            for (final v in p.sellableAs)
              KeyValueRow(
                label: v.name,
                labelHint: _portionHint(l10n, v, portionSizes),
                value: _money(l10n, v.unitPrice, currency),
                strongValue: true,
              ),
            if (showCost)
              KeyValueRow(
                label: l10n.productUnitCost,
                labelHint: l10n.productBottleCostHint,
                value: _money(l10n, p.unitCost, currency),
                strongValue: true,
              ),
          ],
        ),
      );
  }
}

/// "25 ml · 40 per bottle", "4 per bottle" or "the whole bottle". The ml
/// come from the variant's FIXED portion size; without the sizes (failed or
/// still loading) only the count shows.
String? _portionHint(
  AppLocalizations l10n,
  ProductVariant v,
  List<PortionSize> sizes,
) {
  final share = v.conversionQuantity;
  final size = portionSizeOf(v.portionSizeId, sizes);
  if (size?.measureType == PortionMeasure.whole ||
      (share != null && (share - 1).abs() < stockEpsilon)) {
    return l10n.productWholeBottle;
  }
  if (share == null || share <= 0) return null;
  final count = _perBottle.format(1 / share);
  final ml = size?.measureType == PortionMeasure.fixed ? size?.sizeMl : null;
  return ml == null
      ? l10n.productPortionPerBottle(count)
      : l10n.productPortionMlPerBottle(formatCount(ml), count);
}

/// BOTTLE (portion products): size, full and empty weights; a missing value
/// hides its row, no value hides the section.
Widget? _bottle(AppLocalizations l10n, Product p) {
  if (!p.isStockItem || !p.isPortion) return null;
  final rows = [
    if (p.containerSizeMl case final ml?)
      KeyValueRow(
        label: l10n.productBottleSize,
        value: '${formatCount(ml)} ml',
      ),
    if (p.fullWeightG case final g?)
      KeyValueRow(label: l10n.productFullBottle, value: '${formatCount(g)} g'),
    if (p.emptyWeightG case final g?)
      KeyValueRow(
        label: l10n.productEmptyBottle,
        value: p.emptyWeightEstimated
            ? '${formatCount(g)} g · ${l10n.productEstimated}'
            : '${formatCount(g)} g',
      ),
  ];
  if (rows.isEmpty) return null;
  return DetailSection(
    title: l10n.productBottle,
    child: DetailCard(children: rows),
  );
}

/// The details' frame while there is no product to draw (skeleton, error,
/// not found): the page, the back button, the content under the bar.
class ProductStateScaffold extends StatelessWidget {
  const ProductStateScaffold({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: UmoColors.page,
        body: UmoPage(
          child: Stack(
            children: [
              ListView(
                padding: EdgeInsets.fromLTRB(
                  UmoSpace.gutter,
                  top + 60,
                  UmoSpace.gutter,
                  124,
                ),
                children: [child],
              ),
              Positioned(
                left: 14,
                top: top,
                height: 56,
                child: Center(
                  child: UmoBackButton(
                    label: context.l10n.productBackToProducts,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The details' shape while they load without a row: the name and meta
/// lines, the chip row, the stock card, then two sections. One status node,
/// "Loading product".
class ProductDetailSkeleton extends StatelessWidget {
  const ProductDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      label: context.l10n.productLoadingA11y,
      excludeSemantics: true,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                _Bar(lineHeight: 36, width: 200, height: 28, radius: 8),
                _Bar(lineHeight: 20, width: 180, height: 14),
                _Bar(lineHeight: 22, width: 64, height: 22, radius: 11),
              ],
            ),
          ),
          UmoCard(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                _Bar(lineHeight: 20, width: 60, height: 14),
                _Bar(lineHeight: 34, width: 120, height: 26, radius: 8),
              ],
            ),
          ),
          _SkeletonSection(rows: 2),
          _SkeletonSection(rows: 3),
        ],
      ),
    );
  }
}

class _SkeletonSection extends StatelessWidget {
  const _SkeletonSection({required this.rows});

  final int rows;

  static const _widths = [96.0, 72.0, 112.0, 84.0];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: _Bar(lineHeight: 22, width: 72, height: 12),
        ),
        UmoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < rows; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: UmoColors.hairline,
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _Bar(lineHeight: 22, width: _widths[i % 4], height: 14),
                      _Bar(
                        lineHeight: 22,
                        width: _widths[(i + 2) % 4],
                        height: 14,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.lineHeight,
    required this.width,
    required this.height,
    this.radius = 6,
  });

  final double lineHeight;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: lineHeight,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        child: Skeleton(width: width, height: height, radius: radius),
      ),
    );
  }
}
