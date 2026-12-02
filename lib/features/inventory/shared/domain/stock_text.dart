import 'package:umo_bars_portal/core/l10n/generated/app_localizations.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/quantity.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';

/// "86 pc", "0.5 pc", "−2 pc": up to 3 decimals, the unit always printed.
String formatStockQuantity(num? quantity, String unit) =>
    formatQuantity(quantity, unit: unit, alwaysUnit: true);

/// A stock item's stock as rows and details print it (null for services
/// and promotions):
/// - no opening stock: "No opening stock yet";
/// - fixed: "86 pc";
/// - variable: each stocked variant's own stock, never the sum: "30 Bottle,
///   12 Six-pack" (variants without opening stock left out);
/// - portion: [portionStockText].
String? stockText(AppLocalizations l10n, Product p) {
  if (!p.isStockItem) return null;
  if (p.pricing == ProductPricing.variable) {
    final stocked = p.independentVariants.where(
      (v) => v.hasOpeningStock != false,
    );
    if (stocked.isEmpty) return l10n.productNoOpeningYet;
    return stocked
        .map((v) => formatStockQuantity(v.stockQuantity, v.name))
        .join(', ');
  }
  if (p.missingOpening) return l10n.productNoOpeningYet;
  return switch (p.pricing) {
    ProductPricing.variable => null,
    ProductPricing.portion => portionStockText(p),
    ProductPricing.fixed => formatStockQuantity(p.stockQuantity, p.unit),
  };
}

/// A portion product's bottles: "3 pc" with none open; with weights the
/// open one in WHOLE grams, as the scale reads it (critic 2): "1 pc + 723
/// g", "723 g" with no sealed one; without weights the portal's portions:
/// "3 pc + 1 Quarter + 3 Shot".
String portionStockText(Product p) {
  final q = p.stockQuantity ?? 0;
  if (q <= 0) return formatStockQuantity(q, p.unit);
  final (whole, rest) = splitBottles(q);
  final sealed = formatStockQuantity(whole, p.unit);
  if (rest < openShareMin) return sealed;
  final grams = openBottleGrams(p, rest);
  final open = grams != null
      ? '${formatCount(grams)} g'
      : remainderText(rest, p.portionVariants);
  if (open == null) return sealed;
  return whole > 0 ? '$sealed + $open' : open;
}

/// Sealed bottles and the open one's share: 1.538 → (1, 0.538). Within
/// [openShareMin] of a whole bottle counts as that bottle: 2.99999 → (3, 0).
(int whole, num rest) splitBottles(num quantity) {
  final whole = (quantity + openShareMin).floor();
  final rest = quantity - whole;
  return (whole, rest < 0 ? 0 : rest);
}

/// What an open bottle holding [share] of its content weighs on the scale,
/// in whole grams: empty + share × content. Null without weights.
int? openBottleGrams(Product p, num share) {
  final empty = p.emptyWeightForCount, liquid = p.liquidWeightG;
  if (empty == null || liquid == null) return null;
  return (empty + share * liquid).round();
}

/// The details hint's figure ("The open bottle should weigh 723 g on the
/// scale."): a portion product with weights and an open bottle, else null.
int? openBottleHintGrams(Product p) {
  if (!p.isStockItem || !p.isPortion || p.missingOpening) return null;
  final q = p.stockQuantity ?? 0;
  if (q <= 0) return null;
  final (_, rest) = splitBottles(q);
  if (rest < openShareMin) return null;
  return openBottleGrams(p, rest);
}

/// An open bottle's [share] in portions, biggest first: "18 Shot",
/// "1 Quarter + 3 Shot"; "4%" when not even the smallest portion fits;
/// null when nothing is left.
String? remainderText(num share, List<ProductVariant> portions) {
  if (share < openShareMin) return null;
  final biggestFirst = [
    ...portions.where((v) => (v.conversionQuantity ?? 0) > 0),
  ]..sort((a, b) => b.conversionQuantity!.compareTo(a.conversionQuantity!));
  var rest = share;
  final parts = <String>[];
  for (final v in biggestFirst) {
    final size = v.conversionQuantity!;
    final n = ((rest + stockEpsilon) / size).floor();
    if (n <= 0) continue;
    parts.add('${formatCount(n)} ${v.name}');
    rest -= n * size;
  }
  if (parts.isEmpty) return '${(share * 100).round()}%';
  return parts.join(' + ');
}

/// A portion product's stock in a stock-count card or a picker row: "3 pc"
/// with nothing open, else "0 full + 1 open" and, with [withRemainder], what
/// the open one holds: "0 full + 1 open (18 Shot)".
String portionSystemText(
  AppLocalizations l10n,
  Product p, {
  bool withRemainder = true,
}) {
  final q = p.stockQuantity ?? 0;
  if (q <= 0) return formatStockQuantity(q, p.unit);
  final (whole, rest) = splitBottles(q);
  if (rest < openShareMin) return formatStockQuantity(whole, p.unit);
  final full = formatCount(whole);
  final remainder = withRemainder
      ? remainderText(rest, p.portionVariants)
      : null;
  return remainder == null
      ? l10n.countFullOpen(full)
      : l10n.countFullOpenWith(full, remainder);
}

/// A product's or variant's stock in a picker row ("In stock 86 pc").
String pickerStockText(AppLocalizations l10n, Product p, [ProductVariant? v]) {
  if (v != null) return formatStockQuantity(v.stockQuantity, p.unit);
  if (p.isPortion) return portionSystemText(l10n, p, withRemainder: false);
  return formatStockQuantity(p.stockQuantity, p.unit);
}

/// "Can still be sold as": each portion's server floor, smallest first
/// ("61 Shot", "6 Quarter", "1 Full bottle"). Empty unless a portion
/// product has stock.
List<({String count, String name})> canStillSellAs(Product p) {
  if (!p.isPortion || (p.stockQuantity ?? 0) <= 0) return const [];
  return [
    for (final v in p.sellableAs)
      (count: formatCount((v.stockQuantity ?? 0).floor()), name: v.name),
  ];
}

/// The price a row shows: "RWF 1,500"; "From RWF 1,500" (the lowest) for
/// variable and portion pricing. Null when the API sent no price.
String? priceText(AppLocalizations l10n, Product p, {String currency = 'RWF'}) {
  if (p.kind != ProductKind.promotion && p.variants.isNotEmpty) {
    final prices = [
      for (final v in p.variants)
        if (v.unitPrice != null) v.unitPrice!,
    ];
    if (prices.isEmpty) return null;
    final lowest = prices.reduce((a, b) => a < b ? a : b);
    return l10n.productPriceFrom(formatMoney(lowest, currency: currency));
  }
  final price = p.unitPrice;
  return price == null ? null : formatMoney(price, currency: currency);
}
