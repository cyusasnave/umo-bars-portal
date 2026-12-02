import 'package:umo_bars_portal/core/l10n/generated/app_localizations.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/purchase_models.dart';

/// How much of a purchase (or one of its lines) went back to the supplier.
enum ReturnedState {
  none,
  partial,
  returned;

  /// "Returned" / "Partially returned"; null for [none] (no chip).
  String? label(AppLocalizations l10n) => switch (this) {
    ReturnedState.none => null,
    ReturnedState.partial => l10n.salePartiallyReturned,
    ReturnedState.returned => l10n.saleReturned,
  };

  /// Both chips are amber.
  ChipTone get tone => ChipTone.caution;
}

const _epsilon = 1e-6;

ReturnedState _state(num quantity, num returned) {
  if (returned <= _epsilon) return ReturnedState.none;
  if (quantity > 0 && returned >= quantity - _epsilon) {
    return ReturnedState.returned;
  }
  return ReturnedState.partial;
}

/// Row and header chip: every unit back → Returned, some → Partially
/// returned (sums over the lines, as the portal).
ReturnedState purchaseReturnedState(Purchase purchase) => _state(
  purchase.items.fold<num>(0, (t, i) => t + i.quantity),
  returnedQuantityOf(purchase),
);

/// A line's chip on the details.
ReturnedState itemReturnedState(PurchaseItem item) =>
    _state(item.quantity, item.returnedQuantity);

/// "Items (4) · 12 returned": the returned units over every line.
num returnedQuantityOf(Purchase purchase) =>
    purchase.items.fold<num>(0, (t, i) => t + i.returnedQuantity);
