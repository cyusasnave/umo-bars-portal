import 'package:umo_bars_portal/core/l10n/generated/app_localizations.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';

/// What a product is, from its `type`.
enum ProductKind {
  /// STANDARD (and anything unknown): counted in stock.
  stockItem,

  /// SERVICE: not counted.
  madeToOrder,

  /// COMBO: several products at one price.
  promotion;

  String label(AppLocalizations l10n) => switch (this) {
    ProductKind.stockItem => l10n.productKindStock,
    ProductKind.madeToOrder => l10n.productKindMadeToOrder,
    ProductKind.promotion => l10n.productKindPromotion,
  };
}

/// How a product is priced (the portal's rule on Edit): portion when any
/// variant follows the bottle, variable with other variants, else fixed.
enum ProductPricing {
  fixed,
  variable,
  portion;

  String label(AppLocalizations l10n) => switch (this) {
    ProductPricing.fixed => l10n.productPricingFixed,
    ProductPricing.variable => l10n.productPricingVariable,
    ProductPricing.portion => l10n.productPricingPortion,
  };
}

/// A stock item's level for its chip, by the server's rule (critic 29): out
/// at or below 0, low under 10. A missing opening stock comes first.
enum StockLevel {
  none,
  low,
  out,
  noOpening;

  /// "Low stock" / "Out of stock" / "No opening stock"; null for [none].
  String? label(AppLocalizations l10n) => switch (this) {
    StockLevel.none => null,
    StockLevel.low => l10n.productsChipLow,
    StockLevel.out => l10n.productsChipOut,
    StockLevel.noOpening => l10n.productsChipNoOpening,
  };

  ChipTone get tone => switch (this) {
    StockLevel.out => ChipTone.danger,
    _ => ChipTone.caution,
  };
}

/// The low-stock bound the server and the portal hard-code.
const lowStockBelow = 10;

StockLevel stockLevelOf(num? quantity) {
  final q = quantity ?? 0;
  if (q <= 0) return StockLevel.out;
  if (q < lowStockBelow) return StockLevel.low;
  return StockLevel.none;
}

/// The one chip a product row shows, by priority: Not for sale, No opening
/// stock, Out of stock, Low stock (stock levels only on stock items).
enum ProductChip {
  notForSale,
  noOpening,
  out,
  low;

  String label(AppLocalizations l10n) => switch (this) {
    ProductChip.notForSale => l10n.productsChipNotForSale,
    ProductChip.noOpening => l10n.productsChipNoOpening,
    ProductChip.out => l10n.productsChipOut,
    ProductChip.low => l10n.productsChipLow,
  };

  ChipTone get tone => switch (this) {
    ProductChip.notForSale => ChipTone.muted,
    ProductChip.out => ChipTone.danger,
    _ => ChipTone.caution,
  };
}

/// Shares below this are rounding noise in a 6-decimal stock.
const stockEpsilon = 1e-6;

/// The board's open-bottle cut-off: a smaller share is rounding left by
/// 6-decimal portion sales (30 × 0.033333), not an open bottle.
const openShareMin = 0.001;

extension ProductKindX on Product {
  ProductKind get kind => switch (type) {
    ProductType.service => ProductKind.madeToOrder,
    ProductType.combo => ProductKind.promotion,
    _ => ProductKind.stockItem,
  };

  bool get isStockItem => kind == ProductKind.stockItem;

  ProductPricing get pricing {
    if (variants.isEmpty) return ProductPricing.fixed;
    if (variants.any((v) => v.isDerived)) return ProductPricing.portion;
    return ProductPricing.variable;
  }

  bool get isPortion => pricing == ProductPricing.portion;
  bool get isVariable => pricing == ProductPricing.variable;

  /// The unit's short name, "pc" when missing.
  String get unit {
    final u = productUnit?.trim() ?? '';
    return u.isEmpty ? 'pc' : u;
  }

  /// Stock items only: with variants, any variant without opening stock;
  /// without, the product's own flag.
  bool get missingOpening {
    if (!isStockItem) return false;
    if (variants.isNotEmpty) {
      return variants.any((v) => v.hasOpeningStock == false);
    }
    return hasOpeningStock != true;
  }

  /// Open bottles can be weighed: a full weight and a content weight.
  bool get canCountByWeight =>
      (fullWeightG ?? 0) > 0 && (liquidWeightG ?? 0) > 0;

  /// Full − content: the empty bottle the scale compares with.
  num? get emptyWeightForCount {
    final full = fullWeightG, liquid = liquidWeightG;
    if (full == null || liquid == null || full <= 0 || liquid <= 0) {
      return null;
    }
    return full - liquid;
  }

  /// Variable pricing's own-stock variants.
  List<ProductVariant> get independentVariants =>
      variants.where((v) => !v.isDerived).toList(growable: false);

  /// Every portion (conversion below 1, i.e. not the whole bottle),
  /// smallest first: Shot, Quarter.
  List<ProductVariant> get portionVariants {
    final list = variants
        .where(
          (v) =>
              v.isDerived &&
              (v.conversionQuantity ?? 0) > 0 &&
              v.conversionQuantity! < 1 - stockEpsilon,
        )
        .toList();
    list.sort((a, b) => a.conversionQuantity!.compareTo(b.conversionQuantity!));
    return list;
  }

  /// Every derived variant, the whole bottle included, smallest first:
  /// "Can still be sold as" and the portion prices.
  List<ProductVariant> get sellableAs {
    final list = variants.where((v) => v.isDerived).toList();
    list.sort(
      (a, b) =>
          (a.conversionQuantity ?? 1).compareTo(b.conversionQuantity ?? 1),
    );
    return list;
  }

  /// What a stock movement or purchase picks a variant from: none for a
  /// portion product (it moves in bottles), else the independent variants
  /// with opening stock.
  List<ProductVariant> get pickableVariants => isPortion
      ? const []
      : variants
            .where((v) => !v.isDerived && v.hasOpeningStock != false)
            .toList(growable: false);

  /// The row and details chip's stock level (server rule on the product's
  /// own stock, the variants' sum for variable products).
  StockLevel get stockLevel {
    if (!isStockItem) return StockLevel.none;
    if (missingOpening) return StockLevel.noOpening;
    return stockLevelOf(stockQuantity);
  }

  ProductChip? get chip {
    if (!isForSale) return ProductChip.notForSale;
    return switch (stockLevel) {
      StockLevel.noOpening => ProductChip.noOpening,
      StockLevel.out => ProductChip.out,
      StockLevel.low => ProductChip.low,
      StockLevel.none => null,
    };
  }
}
