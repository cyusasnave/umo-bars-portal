import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/inventory_changed.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/product_detail.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/purchase_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/purchase_repository.dart';

/// One purchase (GET /core/voucher/{id}) for the business it was opened in:
/// purchase details and the edit form's prefill. A voucher of another type
/// fails as [NotAPurchase] (read as not found). A business switch fails
/// with [PurchaseLeftBusiness].
///
/// It reads again on `ref.invalidate(purchaseDetailProvider(id))` and after
/// every `inventoryChanged(purchases)` bump, keeping the purchase shown
/// meanwhile. Bump after a delete only once the details have closed.
///
/// Map a failure with [purchaseIssueOf].
final purchaseDetailProvider = AsyncNotifierProvider.autoDispose
    .family<PurchaseDetailNotifier, Purchase, String>(
      PurchaseDetailNotifier.new,
      retry: noProviderRetry,
    );

class PurchaseDetailNotifier extends AsyncNotifier<Purchase> {
  PurchaseDetailNotifier(this.id);

  final String id;
  String? _businessId;

  @override
  Future<Purchase> build() async {
    final businessId = ref.watch(activeBusinessIdProvider);
    ref.watch(inventoryChangedProvider(InventoryTopic.purchases));
    if (businessId == null) return Completer<Purchase>().future;
    if (_businessId != null && businessId != _businessId) {
      throw const PurchaseLeftBusiness();
    }
    _businessId = businessId;
    final cancel = CancelToken();
    ref.onDispose(cancel.cancel);
    final purchase = await ref
        .read(purchaseRepositoryProvider)
        .purchase(id, cancelToken: cancel);
    if (!purchase.isPurchase) throw const NotAPurchase();
    return purchase;
  }
}

class PurchaseLeftBusiness implements Exception {
  const PurchaseLeftBusiness();
}

/// GET /core/voucher/{id} answered with a sale or another voucher type.
class NotAPurchase implements Exception {
  const NotAPurchase();
}

RecordIssue purchaseIssueOf(Object? error) => switch (error) {
  NotFoundException() || NotAPurchase() => RecordIssue.notFound,
  ForbiddenException() || PurchaseLeftBusiness() => RecordIssue.leave,
  _ when isOfflineError(error) => RecordIssue.offline,
  _ => RecordIssue.failed,
};
