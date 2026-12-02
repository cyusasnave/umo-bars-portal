import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/count.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/purchase_models.dart';

const _purchases = '/core/voucher/purchase';

/// Page and size below 1 are a 500 on core.
ListParams _safe(ListParams params) => params.copyWith(
  page: params.page < 1 ? 1 : params.page,
  size: params.size < 1 ? 1 : params.size,
);

/// GET /core/voucher/purchase?page=&size=[&search=][&startDate=&endDate=]
/// [&supplier=][&paymentMode=][&product=]: purchase vouchers, newest saved
/// first. Dates are on the voucher date, inclusive; the filters are
/// contains-matches on names.
class PurchasesRequest extends ApiRequest<Paged<Purchase>> {
  PurchasesRequest({required ListParams params, super.cancelToken})
    : super(
        path: _purchases,
        method: HttpMethod.get,
        queryParameters: _safe(params).toQuery(),
        decoder: (body) => Paged.fromJson(body, Purchase.fromJson),
      );
}

/// DELETE /core/voucher/{id}: reverses every line's full quantity and
/// removes a draft completed into it.
class DeletePurchaseRequest extends ApiRequest<String?> {
  DeletePurchaseRequest(String id)
    : super(
        path: '/core/voucher/${Uri.encodeComponent(id)}',
        method: HttpMethod.delete,
        decoder: decodeAck,
      );
}

final purchasesRepositoryProvider = Provider<PurchasesRepository>(
  (ref) => PurchasesRepository(ref.watch(apiClientProvider)),
);

/// The Purchases tab's calls. Reads retry only after a connection error;
/// the delete is sent once.
class PurchasesRepository {
  const PurchasesRepository(this._api);

  final ApiClient<ApiException> _api;

  Future<Paged<Purchase>> purchases(
    ListParams params, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => PurchasesRequest(params: params, cancelToken: cancelToken),
  );

  /// `totalElements` for [params] (size=1): the filter sheet's
  /// "Show N purchases".
  Future<int> count(ListParams params, {CancelToken? cancelToken}) =>
      _api.runRetrying(
        () => CountRequest(_purchases, params, cancelToken: cancelToken),
      );

  Future<void> delete(String id) => _api.run(DeletePurchaseRequest(id));
}
