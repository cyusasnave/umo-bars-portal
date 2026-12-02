import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/inventory_changed.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_repository.dart';

/// One product (GET /core/product/{id}, variants and promotion items
/// loaded) for the business it was opened in: product details, the edit
/// form's prefill, opening stock. Loading while a business switch runs; a
/// switch to another business fails with [ProductLeftBusiness].
///
/// It reads again on `ref.invalidate(productDetailProvider(id))` and after
/// every `inventoryChanged(products)` bump, keeping the product shown as the
/// value meanwhile (and after a failed refetch: inline notice). Bump after a
/// delete only once the details have closed, or they read the 404.
///
/// Map a failure with [productIssueOf].
final productDetailProvider = AsyncNotifierProvider.autoDispose
    .family<ProductDetailNotifier, Product, String>(
      ProductDetailNotifier.new,
      retry: noProviderRetry,
    );

class ProductDetailNotifier extends AsyncNotifier<Product> {
  ProductDetailNotifier(this.id);

  final String id;
  String? _businessId;

  @override
  Future<Product> build() async {
    final businessId = ref.watch(activeBusinessIdProvider);
    ref.watch(inventoryChangedProvider(InventoryTopic.products));
    if (businessId == null) return Completer<Product>().future;
    if (_businessId != null && businessId != _businessId) {
      throw const ProductLeftBusiness();
    }
    _businessId = businessId;
    final cancel = CancelToken();
    ref.onDispose(cancel.cancel);
    return ref.read(productRepositoryProvider).product(id, cancelToken: cancel);
  }

  /// Shows [update] of the product at once (the for-sale switch patches
  /// `isForSale` before its quiet refetch, and reverts on failure). Does
  /// nothing before the product has loaded.
  void patch(Product Function(Product product) update) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(update(current));
  }
}

/// The details were opened in another business than the active one.
class ProductLeftBusiness implements Exception {
  const ProductLeftBusiness();
}

/// What a failed record read means for a details screen (products,
/// purchases, pending purchases).
enum RecordIssue {
  /// 404: "This product is no longer available." with Back.
  notFound,

  /// 403 or a business switch: pop to the list.
  leave,

  /// No connection: the offline card, or the inline notice over the record.
  offline,

  /// Anything else: couldn't load.
  failed,
}

RecordIssue productIssueOf(Object? error) => switch (error) {
  NotFoundException() => RecordIssue.notFound,
  ForbiddenException() || ProductLeftBusiness() => RecordIssue.leave,
  _ when isOfflineError(error) => RecordIssue.offline,
  _ => RecordIssue.failed,
};
