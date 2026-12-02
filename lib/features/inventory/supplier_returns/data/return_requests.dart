import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/data/return_models.dart';

const _returns = '/core/stock-return/purchase-return';
const _window = '/core/configuration/return-window';

/// The server's default when a business never saved a window.
const kDefaultReturnWindowDays = 7;

/// GET /core/stock-return/purchase-return: newest first; `search` matches
/// notes only; dates are on the return date.
class SupplierReturnsRequest extends ApiRequest<Paged<StockReturn>> {
  SupplierReturnsRequest(ListParams params, {super.cancelToken})
    : super(
        path: _returns,
        method: HttpMethod.get,
        queryParameters: params.toQuery(),
        decoder: (body) => Paged.fromJson(body, StockReturn.fromJson),
      );
}

/// DELETE /core/stock-return/{id}: the items go back into stock and the
/// refund voucher is deleted.
class DeleteSupplierReturnRequest extends ApiRequest<String?> {
  DeleteSupplierReturnRequest(String id)
    : super(
        path: '/core/stock-return/${Uri.encodeComponent(id)}',
        method: HttpMethod.delete,
        decoder: decodeAck,
      );
}

/// GET /core/stock-return/voucher-no/{no}: exact number, any voucher type.
class ReturnLookupRequest extends ApiRequest<ReturnLookup> {
  ReturnLookupRequest(String no, {super.cancelToken})
    : super(
        path: '/core/stock-return/voucher-no/${Uri.encodeComponent(no)}',
        method: HttpMethod.get,
        decoder: (body) => decodeObject(body, ReturnLookup.fromJson),
      );
}

/// POST /core/stock-return/purchase-return (approved at once).
class CreateSupplierReturnRequest extends ApiRequest<String?> {
  CreateSupplierReturnRequest(NewReturnInput input)
    : super(
        path: _returns,
        method: HttpMethod.post,
        body: input.toJson(),
        decoder: decodeAck,
      );
}

int? _days(Object? body) {
  final value = asJsonMap(envelopeData(body))['returnWindowDays'];
  return switch (value) {
    int v => v,
    num v => v.round(),
    String v => int.tryParse(v.trim()),
    _ => null,
  };
}

/// GET /core/configuration/return-window: 404 until first saved.
class ReturnWindowRequest extends ApiRequest<int?> {
  ReturnWindowRequest({super.cancelToken})
    : super(path: _window, method: HttpMethod.get, decoder: _days);
}

/// POST /core/configuration/return-window: creates or updates it.
class SaveReturnWindowRequest extends ApiRequest<int?> {
  SaveReturnWindowRequest(int days)
    : super(
        path: _window,
        method: HttpMethod.post,
        body: {'returnWindowDays': days},
        decoder: _days,
      );
}

final supplierReturnRepositoryProvider = Provider<SupplierReturnRepository>(
  (ref) => SupplierReturnRepository(ref.watch(apiClientProvider)),
);

/// Supplier returns' calls; each throws [ApiException]. Reads retry after
/// a connection error; the create (not deduplicated by the server), the
/// delete and the window save are sent once.
class SupplierReturnRepository {
  const SupplierReturnRepository(this._api);

  final ApiClient<ApiException> _api;

  Future<Paged<StockReturn>> list(
    ListParams params, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => SupplierReturnsRequest(params, cancelToken: cancelToken),
  );

  Future<void> delete(String id) => _api.run(DeleteSupplierReturnRequest(id));

  /// [no] already trimmed and uppercased.
  Future<ReturnLookup> lookup(String no, {CancelToken? cancelToken}) =>
      _api.runRetrying(() => ReturnLookupRequest(no, cancelToken: cancelToken));

  Future<void> create(NewReturnInput input) =>
      _api.run(CreateSupplierReturnRequest(input));

  /// The window in days; [kDefaultReturnWindowDays] when never saved.
  Future<int> returnWindow({CancelToken? cancelToken}) async {
    try {
      final days = await _api.runRetrying(
        () => ReturnWindowRequest(cancelToken: cancelToken),
      );
      return days ?? kDefaultReturnWindowDays;
    } on NotFoundException {
      return kDefaultReturnWindowDays;
    }
  }

  /// The saved window; [days] when the answer doesn't carry it.
  Future<int> saveReturnWindow(int days) async {
    final saved = await _api.run<int?>(SaveReturnWindowRequest(days));
    return saved ?? days;
  }
}
