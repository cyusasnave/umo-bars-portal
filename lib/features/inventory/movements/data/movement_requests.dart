import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/features/inventory/movements/data/movement_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/movement_kind.dart';

const _base = '/core/stock-adjustment';

/// Page and size below 1 are a 500 on core.
ListParams _safe(ListParams params) => params.copyWith(
  page: params.page < 1 ? 1 : params.page,
  size: params.size < 1 ? 1 : params.size,
);

/// GET /core/stock-adjustment/{kind}?page=&size=[&search=][&startDate=
/// &endDate=]: newest recorded first, every status mixed (the portal sends
/// none). The search matches the product's name or the reason.
class MovementsRequest extends ApiRequest<Paged<StockMovement>> {
  MovementsRequest(MovementKind kind, ListParams params, {super.cancelToken})
    : super(
        path: '$_base/${kind.apiPath}',
        method: HttpMethod.get,
        queryParameters: _safe(params).toQuery(),
        decoder: (body) => Paged.fromJson(body, StockMovement.fromJson),
      );
}

/// POST /core/stock-adjustment/{kind}/bulk?autoApprove=true with a bare
/// JSON array, one entry per card. One transaction: one refusal saves
/// nothing. A cashier's entries stay PENDING whatever autoApprove says.
class CreateMovementsRequest extends ApiRequest<List<StockMovement>> {
  CreateMovementsRequest(MovementKind kind, List<Map<String, Object?>> entries)
    : super(
        path: '$_base/${kind.apiPath}/bulk',
        method: HttpMethod.post,
        queryParameters: const {'autoApprove': 'true'},
        body: entries,
        decoder: (body) => decodeList(body, StockMovement.fromJson),
      );
}

/// DELETE /core/stock-adjustment/{id}: an approved entry's stock change is
/// reversed (400 "Insufficient stock for product '…'…" when it can't be);
/// a pending one is just removed.
class DeleteMovementRequest extends ApiRequest<String?> {
  DeleteMovementRequest(String id)
    : super(
        path: '$_base/${Uri.encodeComponent(id)}',
        method: HttpMethod.delete,
        decoder: decodeAck,
      );
}

final movementRepositoryProvider = Provider<MovementRepository>(
  (ref) => MovementRepository(ref.watch(apiClientProvider)),
);

/// The movement calls. Every method throws [ApiException]. Only the list is
/// retried after a connection error; the bulk create carries no client id
/// and is never retried (critic 51), nor is a delete.
class MovementRepository {
  const MovementRepository(this._api);

  final ApiClient<ApiException> _api;

  Future<Paged<StockMovement>> list(
    MovementKind kind,
    ListParams params, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => MovementsRequest(kind, params, cancelToken: cancelToken),
  );

  Future<List<StockMovement>> create(
    MovementKind kind,
    List<Map<String, Object?>> entries,
  ) => _api.run(CreateMovementsRequest(kind, entries));

  Future<void> delete(String id) => _api.run(DeleteMovementRequest(id));
}
