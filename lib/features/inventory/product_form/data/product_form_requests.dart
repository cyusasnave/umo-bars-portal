import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/product_kind.dart';

/// The endpoint segment of a product kind: /standard, /service or /combo.
String productKindSegment(ProductKind kind) => switch (kind) {
  ProductKind.stockItem => 'standard',
  ProductKind.madeToOrder => 'service',
  ProductKind.promotion => 'combo',
};

/// The saved product's id; create and update answer with an incomplete
/// product, so nothing else of it is read.
String? _savedId(Object? body) {
  final id = asJsonMap(envelopeData(body))['id'];
  final text = id == null ? '' : '$id'.trim();
  return text.isEmpty ? null : text;
}

/// GET /core/product-category without kind, page or size: every product
/// category (no other-income ones), oldest first, with its productType.
class FormCategoriesRequest extends ApiRequest<List<InventoryCategory>> {
  FormCategoriesRequest({super.cancelToken})
    : super(
        path: '/core/product-category',
        method: HttpMethod.get,
        decoder: (body) => decodeList(body, InventoryCategory.fromJson),
      );
}

/// POST /core/product/{standard|service|combo} with the whole form.
class CreateProductRequest extends ApiRequest<String?> {
  CreateProductRequest(ProductKind kind, Map<String, Object?> body)
    : super(
        path: '/core/product/${productKindSegment(kind)}',
        method: HttpMethod.post,
        body: body,
        decoder: _savedId,
      );
}

/// PUT /core/product/{id}/{standard|service|combo}: replaces the whole
/// record (a variant or item left out is deleted, null clears).
class UpdateProductRequest extends ApiRequest<String?> {
  UpdateProductRequest(String id, ProductKind kind, Map<String, Object?> body)
    : super(
        path:
            '/core/product/${Uri.encodeComponent(id)}/'
            '${productKindSegment(kind)}',
        method: HttpMethod.put,
        body: body,
        decoder: _savedId,
      );
}

final productFormRepositoryProvider = Provider<ProductFormRepository>(
  (ref) => ProductFormRepository(ref.watch(apiClientProvider)),
);

/// The product form's own calls. Writes go through [ApiRun.run] only: a
/// product create is not deduplicated by the server, so nothing is retried
/// on its own (critic 51).
class ProductFormRepository {
  const ProductFormRepository(this._api);

  final ApiClient<ApiException> _api;

  Future<List<InventoryCategory>> categories({CancelToken? cancelToken}) =>
      _api.runRetrying(() => FormCategoriesRequest(cancelToken: cancelToken));

  Future<String?> create(ProductKind kind, Map<String, Object?> body) =>
      _api.run(CreateProductRequest(kind, body));

  Future<String?> update(
    String id,
    ProductKind kind,
    Map<String, Object?> body,
  ) => _api.run(UpdateProductRequest(id, kind, body));
}
