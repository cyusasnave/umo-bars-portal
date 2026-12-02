import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/l10n/generated/app_localizations.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_repository.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/unit_cost.dart';

FutureProvider<List<Product>> _productList(
  Future<List<Product>> Function(ProductRepository repo, CancelToken cancel)
  load,
) => FutureProvider.autoDispose<List<Product>>((ref) async {
  final businessId = ref.watch(activeBusinessIdProvider);
  if (businessId == null) return Completer<List<Product>>().future;
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  final products = await load(ref.read(productRepositoryProvider), cancel);
  return [...products]
    ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
}, retry: noProviderRetry);

/// GET /core/product/selection, A–Z: the stock items with opening stock
/// (variants with opening stock only), with their stock. Unpaged: a form
/// watches it while it is open, so it is read once per opening (the system
/// quantities too), searched and scan-matched on the phone, and dropped on
/// close. The product picker and the scan read it.
final productSelectionProvider = _productList(
  (repo, cancel) => repo.selection(cancelToken: cancel),
);

/// GET /core/product/selection/combo-items, A–Z: the promotion item picker's
/// source (made-to-order products and stock items with opening stock).
/// Watched by the product form while it is open.
final comboItemsProvider = _productList(
  (repo, cancel) => repo.comboItems(cancelToken: cancel),
);

/// Which form the product picker serves: its source, title, row lines and
/// which rows can't be picked.
enum ProductPickerPurpose {
  /// The purchase form: "{category} · unit cost RWF 1,050", variants with
  /// their unit cost.
  purchase,

  /// New stock adjustment: "{category} · In stock 86 pc".
  count,

  /// Damage, theft or loss, sample or gift: as [count], leaving out
  /// products and variants with no stock.
  removal,

  /// The product form's promotion items (combo-items source): one row per
  /// variant ("Chips · Large"), "{category} · stock: 86 pc" or "· made to
  /// order"; out-of-stock stock items and made-to-order products not for
  /// sale dimmed.
  promotion;

  bool get usesComboItems => this == ProductPickerPurpose.promotion;
}

/// A line key: the variant's id for a variant, else the product's. Forms
/// keep the keys of their lines and pass them as the picker's `exclude`.
String selectionKey(String productId, String? variantId) =>
    variantId ?? productId;

/// What the product picker (or a scan) returns: a product, and the variant
/// picked for a variable product. Portion products come back without a
/// variant: they move in whole bottles.
@immutable
class SelectedProduct {
  const SelectedProduct(this.product, [this.variant]);

  final Product product;
  final ProductVariant? variant;

  String get key => selectionKey(product.id, variant?.id);
  String get productId => product.id;
  String? get variantId => variant?.id;

  /// "Heineken 33 cl · Bottle" for a variant, else the product's name.
  String label(AppLocalizations l10n) => variant == null
      ? product.name
      : l10n.variantLineName(product.name, variant!.name);

  /// The variant's stock, else the product's (bottles for portion products).
  num get stockQuantity =>
      (variant != null ? variant!.stockQuantity : product.stockQuantity) ?? 0;

  /// The unit cost now: the purchase line's "Current unit cost".
  num get currentUnitCost => currentUnitCostOf(product, variant);

  String get unit => product.unit;
  bool get isPortion => product.isPortion;

  @override
  bool operator ==(Object other) =>
      other is SelectedProduct &&
      other.product.id == product.id &&
      other.variant?.id == variant?.id;

  @override
  int get hashCode => Object.hash(product.id, variant?.id);
}
