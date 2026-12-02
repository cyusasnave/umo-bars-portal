import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';

/// [total] ÷ [quantity] rounded to 2 dp, as it is sent (the column's scale);
/// 0 for no quantity. Screens show it whole with `formatMoney`.
num unitCostOf(num total, num quantity) {
  if (quantity <= 0) return 0;
  return ((total / quantity) * 100).round() / 100;
}

/// The cost changed enough to offer "Update unit cost" (the portal's rule):
/// a new cost above 0 more than 0.001 away from the current one.
bool unitCostChanged(num newCost, num currentCost) =>
    newCost > 0 && (newCost - currentCost).abs() > 0.001;

/// What one unit costs now: an independent variant's own cost, else the
/// product's (a portion product's cost per bottle), else 0.
num currentUnitCostOf(Product product, [ProductVariant? variant]) {
  if (variant != null && !variant.isDerived && variant.unitCost != null) {
    return variant.unitCost!;
  }
  return product.unitCost ?? 0;
}
