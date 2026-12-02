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

const _drafts = '/core/purchase-draft';
const _pending = {'status': 'PENDING'};

ListParams _pendingOnly(ListParams params) => ListParams(
  page: params.page < 1 ? 1 : params.page,
  size: params.size < 1 ? 1 : params.size,
  search: params.search,
  startDate: params.startDate,
  endDate: params.endDate,
  filters: {...params.filters, ..._pending},
);

/// GET /core/purchase-draft?status=PENDING&page=&size=[&search=]
/// [&startDate=&endDate=]: purchases recorded in the bar app, newest first.
/// Dates are on the received date, inclusive.
class PurchaseDraftsRequest extends ApiRequest<Paged<PurchaseDraft>> {
  PurchaseDraftsRequest({required ListParams params, super.cancelToken})
    : super(
        path: _drafts,
        method: HttpMethod.get,
        queryParameters: _pendingOnly(params).toQuery(),
        decoder: (body) => Paged.fromJson(body, PurchaseDraft.fromJson),
      );
}

/// DELETE /core/purchase-draft/{id}: takes the delivery's stock back out.
/// 400 when part of it was already sold, 409 once completed, 404 once gone.
class DiscardDraftRequest extends ApiRequest<String?> {
  DiscardDraftRequest(String id)
    : super(
        path: '$_drafts/${Uri.encodeComponent(id)}',
        method: HttpMethod.delete,
        decoder: decodeAck,
      );
}

final draftsRepositoryProvider = Provider<DraftsRepository>(
  (ref) => DraftsRepository(ref.watch(apiClientProvider)),
);

/// The Pending from app tab's calls. Reads retry only after a connection
/// error; the discard is sent once.
class DraftsRepository {
  const DraftsRepository(this._api);

  final ApiClient<ApiException> _api;

  Future<Paged<PurchaseDraft>> drafts(
    ListParams params, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => PurchaseDraftsRequest(params: params, cancelToken: cancelToken),
  );

  /// Every pending purchase of the business (no dates, no search): the tab
  /// badge, as the portal counts it.
  Future<int> pendingCount({CancelToken? cancelToken}) => _api.runRetrying(
    () => CountRequest(
      _drafts,
      const ListParams(filters: _pending),
      cancelToken: cancelToken,
    ),
  );

  Future<void> discard(String id) => _api.run(DiscardDraftRequest(id));
}
