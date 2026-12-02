import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_requests.dart';

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepository(ref.watch(apiClientProvider)),
);

/// The product reads two or more inventory features share. Every method
/// throws [ApiException]; only connection errors are retried, twice
/// ([ApiRun.runRetrying]), so providers pass `retry: noProviderRetry`.
class ProductRepository {
  const ProductRepository(this._api);

  final ApiClient<ApiException> _api;

  Future<Product> product(
    String id, {
    bool onlyVariantsWithOpeningStock = false,
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => ProductRequest(
      id,
      onlyVariantsWithOpeningStock: onlyVariantsWithOpeningStock,
      cancelToken: cancelToken,
    ),
  );

  Future<List<Product>> selection({CancelToken? cancelToken}) =>
      _api.runRetrying(() => ProductSelectionRequest(cancelToken: cancelToken));

  Future<List<Product>> comboItems({CancelToken? cancelToken}) =>
      _api.runRetrying(() => ComboItemsRequest(cancelToken: cancelToken));

  Future<List<ProductUnit>> baseUnits({CancelToken? cancelToken}) =>
      _api.runRetrying(() => BaseUnitsRequest(cancelToken: cancelToken));

  Future<List<PortionSize>> portionSizes({CancelToken? cancelToken}) =>
      _api.runRetrying(() => PortionSizesRequest(cancelToken: cancelToken));
}
