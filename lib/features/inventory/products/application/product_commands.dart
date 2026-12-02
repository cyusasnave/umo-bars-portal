import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/features/inventory/products/application/product_counts.dart';
import 'package:umo_bars_portal/features/inventory/products/application/products_list.dart';
import 'package:umo_bars_portal/features/inventory/products/data/products_requests.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/inventory_changed.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/product_detail.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';

/// PATCH the product's availability, then show it at once on the details
/// and read everything again quietly: the details, Products' rows and chip
/// counts, and Home's out-of-stock bell (it lists for-sale products only).
/// Throws the call's error; nothing changes then.
Future<void> setProductForSale(
  WidgetRef ref,
  Product product, {
  required bool isForSale,
}) async {
  await ref
      .read(productsRepositoryProvider)
      .setForSale(product.id, isForSale: isForSale);
  ref
      .read(productDetailProvider(product.id).notifier)
      .patch((p) => p.copyWith(isForSale: isForSale));
  ref.inventoryChanged({InventoryTopic.products}, stockMoved: true);
}

/// DELETE the product. The caller leaves the details first, then calls
/// [productDeleted] once the row has left the list.
Future<void> deleteProduct(WidgetRef ref, String id) =>
    ref.read(productsRepositoryProvider).delete(id);

/// After a delete, once the details are gone: every list and count reads
/// again, and Home's out-of-stock bell.
void productDeleted(WidgetRef ref) =>
    ref.inventoryChanged({InventoryTopic.products}, stockMoved: true);

/// The details found the product gone (404): Products reads page 1 and the
/// counts again, if it is open. The details provider isn't bumped, so it
/// doesn't ask for the missing record again.
void refreshProductLists(WidgetRef ref) {
  if (ref.exists(productsListProvider)) {
    unawaited(ref.read(productsListProvider.notifier).refresh());
  }
  if (ref.exists(productCountsProvider)) {
    ref.read(productCountsProvider.notifier).refresh();
  }
}
