import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/count.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/features/orders/data/orders_models.dart';
import 'package:umo_bars_portal/features/orders/data/orders_requests.dart';

final ordersRepositoryProvider = Provider<OrdersRepository>(
  (ref) => OrdersRepository(ref.watch(apiClientProvider)),
);

/// Orders' calls. Every method throws [ApiException] (or a
/// [FormatException] for an unreadable body). Only connection errors are
/// retried, twice ([ApiRun.runRetrying]); providers that use it pass
/// `retry: noProviderRetry`.
class OrdersRepository {
  const OrdersRepository(this._api);

  final ApiClient<ApiException> _api;

  static const _drafts = '/core/voucher/sales/draft';
  static const _sales = '/core/voucher/sales';

  /// A page of open tabs or paid bills. [params] carries page, size, search
  /// and the business dates; the status is added here.
  Future<Paged<SaleDraft>> drafts(
    DraftStatus status,
    ListParams params, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => SaleDraftsRequest(
      status: status,
      params: params,
      cancelToken: cancelToken,
    ),
  );

  Future<SaleDraft> draft(String id, {CancelToken? cancelToken}) =>
      _api.runRetrying(() => SaleDraftRequest(id, cancelToken: cancelToken));

  /// `totalElements` of [status]'s drafts for [params] (size=1).
  Future<int> draftsCount(
    DraftStatus status,
    ListParams params, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => CountRequest(
      _drafts,
      ListParams(
        search: params.search,
        businessDateFrom: params.businessDateFrom,
        businessDateTo: params.businessDateTo,
        filters: {...params.filters, 'status': status.wire},
      ),
      cancelToken: cancelToken,
    ),
  );

  /// A page of closed sales; [params] carries the filters as single values.
  Future<Paged<Sale>> sales(ListParams params, {CancelToken? cancelToken}) =>
      _api.runRetrying(
        () => SalesRequest(params: params, cancelToken: cancelToken),
      );

  /// `totalElements` of the closed sales for [params] (size=1): the filter
  /// sheet's "Show N sales".
  Future<int> salesCount(ListParams params, {CancelToken? cancelToken}) =>
      _api.runRetrying(
        () => CountRequest(_sales, params, cancelToken: cancelToken),
      );

  Future<Sale> sale(String id, {CancelToken? cancelToken}) =>
      _api.runRetrying(() => SaleRequest(id, cancelToken: cancelToken));
}
