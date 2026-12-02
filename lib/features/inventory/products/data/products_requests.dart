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
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';

/// The products list and its counts.
const productsPath = '/core/product';

String _one(String id) => '$productsPath/${Uri.encodeComponent(id)}';

/// Page and size below 1 are a 500 on core.
ListParams _safe(ListParams params) => params.copyWith(
  page: params.page < 1 ? 1 : params.page,
  size: params.size < 1 ? 1 : params.size,
);

/// GET /core/product?page=&size=[&search][&category][&isAvailableForSale]
/// [&stockCapacity][&missingOpeningStock]: newest product first, every
/// variant and promotion item included, so a row can seed the details.
class ProductsPageRequest extends ApiRequest<Paged<Product>> {
  ProductsPageRequest({required ListParams params, super.cancelToken})
    : super(
        path: productsPath,
        method: HttpMethod.get,
        queryParameters: _safe(params).toQuery(),
        decoder: (body) => Paged.fromJson(body, Product.fromJson),
      );
}

/// PATCH /core/product/{id}/availability-for-sale?isForSale= with an empty
/// body. The answer is an incomplete product, so it is not read: the
/// details read the record again.
class SetProductForSaleRequest extends ApiRequest<String?> {
  SetProductForSaleRequest(String id, {required bool isForSale})
    : super(
        path: '${_one(id)}/availability-for-sale',
        method: HttpMethod.patch,
        queryParameters: {'isForSale': '$isForSale'},
        body: const <String, Object?>{},
        decoder: decodeAck,
      );
}

/// DELETE /core/product/{id}: a soft delete with its variants and its own
/// promotion lines. No server guard (critic 28).
class DeleteProductRequest extends ApiRequest<String?> {
  DeleteProductRequest(String id)
    : super(path: _one(id), method: HttpMethod.delete, decoder: decodeAck);
}

final productsRepositoryProvider = Provider<ProductsRepository>(
  (ref) => ProductsRepository(ref.watch(apiClientProvider)),
);

/// Products' own calls. Reads retry connection errors ([ApiRun.runRetrying]);
/// the for-sale switch and the delete are sent once.
class ProductsRepository {
  const ProductsRepository(this._api);

  final ApiClient<ApiException> _api;

  Future<Paged<Product>> page(ListParams params, {CancelToken? cancelToken}) =>
      _api.runRetrying(
        () => ProductsPageRequest(params: params, cancelToken: cancelToken),
      );

  /// `totalElements` for [params] (size=1): the filter sheet's "Show N".
  Future<int> count(ListParams params, {CancelToken? cancelToken}) =>
      _api.runRetrying(
        () => CountRequest(productsPath, params, cancelToken: cancelToken),
      );

  Future<void> setForSale(String id, {required bool isForSale}) =>
      _api.run(SetProductForSaleRequest(id, isForSale: isForSale));

  Future<void> delete(String id) => _api.run(DeleteProductRequest(id));
}
