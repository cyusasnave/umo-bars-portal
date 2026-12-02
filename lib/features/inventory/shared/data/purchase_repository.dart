import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/purchase_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/purchase_requests.dart';

final purchaseRepositoryProvider = Provider<PurchaseRepository>(
  (ref) => PurchaseRepository(ref.watch(apiClientProvider)),
);

/// The purchase reads shared by Purchases, the purchase form and supplier
/// returns. Every method throws [ApiException]; only connection errors are
/// retried, twice ([ApiRun.runRetrying]).
class PurchaseRepository {
  const PurchaseRepository(this._api);

  final ApiClient<ApiException> _api;

  Future<Purchase> purchase(String id, {CancelToken? cancelToken}) =>
      _api.runRetrying(() => PurchaseRequest(id, cancelToken: cancelToken));

  Future<PurchaseDraft> draft(String id, {CancelToken? cancelToken}) => _api
      .runRetrying(() => PurchaseDraftRequest(id, cancelToken: cancelToken));
}
