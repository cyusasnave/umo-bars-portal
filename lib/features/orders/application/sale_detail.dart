import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/orders/data/orders_models.dart';
import 'package:umo_bars_portal/features/orders/data/orders_repository.dart';

/// One sale (GET /core/voucher/{id}) for the sale screen, read for the
/// business it was opened in. Loading while a business switch runs; a
/// switch to another business fails with [SaleLeftBusiness]. Fetch again
/// with `ref.invalidate(saleDetailProvider(id))`: the sale shown stays as
/// the value while it reloads or after it fails (inline notice).
///
/// Map a failure with [saleIssueOf].
final saleDetailProvider = AsyncNotifierProvider.autoDispose
    .family<SaleDetailNotifier, Sale, String>(
      SaleDetailNotifier.new,
      retry: noProviderRetry,
    );

class SaleDetailNotifier extends AsyncNotifier<Sale> {
  SaleDetailNotifier(this.id);

  final String id;
  String? _businessId;

  @override
  Future<Sale> build() async {
    final businessId = ref.watch(activeBusinessIdProvider);
    if (businessId == null) return Completer<Sale>().future;
    if (_businessId != null && businessId != _businessId) {
      throw const SaleLeftBusiness();
    }
    _businessId = businessId;
    final cancel = CancelToken();
    ref.onDispose(cancel.cancel);
    return ref.read(ordersRepositoryProvider).sale(id, cancelToken: cancel);
  }
}

/// The sale screen was opened in another business than the active one.
class SaleLeftBusiness implements Exception {
  const SaleLeftBusiness();
}

/// What a failed sale read means for the screen.
enum SaleIssue {
  /// 404: "This sale is no longer available" with Back.
  notFound,

  /// 403 or a business switch: pop to Orders.
  leave,

  /// No connection: the offline card, or the inline notice over the sale.
  offline,

  /// Anything else: couldn't load.
  failed,
}

SaleIssue saleIssueOf(Object? error) => switch (error) {
  NotFoundException() => SaleIssue.notFound,
  ForbiddenException() || SaleLeftBusiness() => SaleIssue.leave,
  _ when isOfflineError(error) => SaleIssue.offline,
  _ => SaleIssue.failed,
};
