import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/home/application/out_of_stock.dart';
import 'package:umo_bars_portal/features/inventory/product_setup/data/opening_stock_requests.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/inventory_changed.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_repository.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/unit_cost.dart';
import 'package:umo_bars_portal/features/inventory/shared/presentation/open_bottle_counter.dart';

/// The product Opening stock is for, read again on every opening (GET
/// /core/product/{id}, no cache) so the opening-stock flags are fresh.
final openingStockProductProvider = FutureProvider.autoDispose
    .family<Product, String>((ref, id) {
      final businessId = ref.watch(activeBusinessIdProvider);
      if (businessId == null) return Completer<Product>().future;
      final cancel = CancelToken();
      ref.onDispose(cancel.cancel);
      return ref
          .read(productRepositoryProvider)
          .product(id, cancelToken: cancel);
    }, retry: noProviderRetry);

/// What Opening stock shows for a loaded product.
enum OpeningStockPhase {
  /// Not a stock item: "Opening stock is only for stock items."
  notStockItem,

  /// Already set (every variant, for a product with variants).
  alreadySet,
  form,
}

OpeningStockPhase openingStockPhaseOf(Product p) {
  if (!p.isStockItem) return OpeningStockPhase.notStockItem;
  if (!p.missingOpening) return OpeningStockPhase.alreadySet;
  return OpeningStockPhase.form;
}

/// A variable product's variants still without opening stock, in the
/// server's order.
List<ProductVariant> variantsWithoutOpening(Product p) => [
  for (final v in p.variants)
    if (!v.isDerived && v.hasOpeningStock == false) v,
];

/// No variant has opening stock yet: the multi-price endpoint, which needs
/// every variant; otherwise the new-variants one.
bool firstVariantsOpening(Product p) =>
    p.independentVariants.every((v) => v.hasOpeningStock != true);

/// "Cost for purchase quantity" and "Purchase quantity" as typed.
@immutable
class OpeningCost {
  const OpeningCost({this.amount, this.purchaseQuantity});

  /// Whole RWF; null while blank.
  final int? amount;
  final int? purchaseQuantity;

  /// At least RWF 1 for at least 1, and the rounded unit cost at least 0.01
  /// (the portal's floor; the server refuses 0).
  bool get isValid =>
      (amount ?? 0) >= 1 &&
      (purchaseQuantity ?? 0) >= 1 &&
      unitCostOf(amount!, purchaseQuantity!) >= 0.01;

  /// Sent rounded to 2 dp (critic 20); shown whole with `formatMoney`.
  num get unitCost => isValid ? unitCostOf(amount!, purchaseQuantity!) : 0;
}

/// What Opening stock sends, by pricing.
sealed class OpeningStockEntry {
  const OpeningStockEntry();
}

/// Fixed price: one quantity (0 allowed).
final class FixedOpening extends OpeningStockEntry {
  const FixedOpening({required this.quantity, required this.cost});

  final num quantity;
  final OpeningCost cost;
}

/// Portion pricing: sealed bottles plus each open one.
final class PortionOpening extends OpeningStockEntry {
  const PortionOpening({
    required this.sealed,
    required this.open,
    required this.cost,
  });

  final int sealed;
  final List<OpenBottle> open;
  final OpeningCost cost;
}

/// Variable pricing: every variant still without opening stock.
final class VariantsOpening extends OpeningStockEntry {
  const VariantsOpening({required this.variants, required this.firstTime});

  final List<({String variantId, num quantity, OpeningCost cost})> variants;
  final bool firstTime;
}

/// Why a save didn't go through.
sealed class OpeningStockFailure {
  const OpeningStockFailure();
}

/// 409 "already been recorded": the drawn already-set state.
final class OpeningAlreadySet extends OpeningStockFailure {
  const OpeningAlreadySet();
}

/// A refusal that names one open bottle ("Open unit 2 of … weighs more than
/// a full one …"): shown on that bottle's card. [index] is 0-based.
final class OpeningBottleRefused extends OpeningStockFailure {
  const OpeningBottleRefused(this.index, this.message);

  final int index;
  final String message;
}

/// No answer at all: nothing was saved; the form stays as typed.
final class OpeningOffline extends OpeningStockFailure {
  const OpeningOffline();
}

/// Sent but timed out: it may have been saved (critic 52).
final class OpeningUnknownOutcome extends OpeningStockFailure {
  const OpeningUnknownOutcome();
}

/// Any other refusal: the server's message (null for a generic one).
final class OpeningRefused extends OpeningStockFailure {
  const OpeningRefused(this.message);

  final String? message;
}

final _openUnit = RegExp(r'Open unit (\d+) of', caseSensitive: false);

OpeningStockFailure openingFailureOf(Object error) {
  if (error is TimeoutException) return const OpeningUnknownOutcome();
  if (isOfflineError(error)) return const OpeningOffline();
  final message = error is ApiException ? error.message : null;
  final lower = message?.toLowerCase() ?? '';
  if (error is ConflictException && lower.contains('already been recorded')) {
    return const OpeningAlreadySet();
  }
  if (message != null && error is! ServerException) {
    final match = _openUnit.firstMatch(message);
    if (match != null) {
      return OpeningBottleRefused(int.parse(match.group(1)!) - 1, message);
    }
  }
  return OpeningRefused(error is ServerException ? null : message);
}

/// Sends [entry] for [product]. Throws what the call threw; map it with
/// [openingFailureOf]. Once it succeeds, Products, the details and Home's
/// out-of-stock bell are fetched again, also when the form has closed in
/// the meantime ([container] outlives it).
Future<void> submitOpeningStock(
  ProviderContainer container,
  Product product,
  OpeningStockEntry entry,
) async {
  final repository = container.read(openingStockRepositoryProvider);
  switch (entry) {
    case FixedOpening(:final quantity, :final cost):
      await repository.setQuantity(product.id, quantity, cost.unitCost);
    case PortionOpening(:final sealed, :final open, :final cost):
      await repository.setCount(
        product.id,
        bottleCountJson(sealed, open),
        cost.unitCost,
      );
    case VariantsOpening(:final variants, :final firstTime):
      await repository.setVariants(product.id, [
        for (final v in variants)
          (
            variantId: v.variantId,
            quantity: v.quantity,
            unitCost: v.cost.unitCost,
          ),
      ], firstTime: firstTime);
  }
  openingStockChanged(container);
}

/// Fetches Products, the details and Home's out-of-stock bell again: after a
/// save, and after one that may have gone through (critic 52).
void openingStockChanged(ProviderContainer container) {
  container
      .read(inventoryChangedProvider(InventoryTopic.products).notifier)
      .bump();
  if (container.exists(outOfStockProvider)) {
    container.invalidate(outOfStockProvider);
  }
}
