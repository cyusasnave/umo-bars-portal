import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';

const _categories = '/core/product-category';

String _one(String id) => '$_categories/${Uri.encodeComponent(id)}';

/// What a category holds: stock items, made-to-order products, or money
/// that is not a sale.
enum CategoryType { standard, service, otherIncome }

/// The portal's rule: other income first, then SERVICE, else (a missing
/// type too) a stock item.
CategoryType categoryTypeOf(InventoryCategory c) {
  if (c.otherIncome) return CategoryType.otherIncome;
  if (c.productType == ProductType.service) return CategoryType.service;
  return CategoryType.standard;
}

Map<String, Object?> _body(String name, CategoryType type) =>
    type == CategoryType.otherIncome
    ? {'name': name, 'otherIncome': true}
    : {
        'name': name,
        'otherIncome': false,
        'productType': type == CategoryType.service ? 'SERVICE' : 'STANDARD',
      };

/// GET /core/product-category?kind=ALL without page or size: every category
/// (product and other income), oldest first.
class CategoriesRequest extends ApiRequest<List<InventoryCategory>> {
  CategoriesRequest({super.cancelToken})
    : super(
        path: _categories,
        method: HttpMethod.get,
        queryParameters: const {'kind': 'ALL'},
        decoder: (body) => decodeList(body, InventoryCategory.fromJson),
      );
}

/// POST /core/product-category. 409 "Category with name '…' already exists".
class CreateCategoryRequest extends ApiRequest<String?> {
  CreateCategoryRequest(String name, CategoryType type)
    : super(
        path: _categories,
        method: HttpMethod.post,
        body: _body(name, type),
        decoder: decodeAck,
      );
}

/// PUT /core/product-category/{id}. Other income never switches; 409 for a
/// taken name or a type change while it holds products of its type.
class UpdateCategoryRequest extends ApiRequest<String?> {
  UpdateCategoryRequest(String id, String name, CategoryType type)
    : super(
        path: _one(id),
        method: HttpMethod.put,
        body: _body(name, type),
        decoder: decodeAck,
      );
}

/// DELETE /core/product-category/{id}. 409 "'…' still holds N product(s)".
class DeleteCategoryRequest extends ApiRequest<String?> {
  DeleteCategoryRequest(String id)
    : super(path: _one(id), method: HttpMethod.delete, decoder: decodeAck);
}

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => CategoryRepository(ref.watch(apiClientProvider)),
);

/// Categories' calls. Only the list retries after a connection error; writes
/// are sent once (critic 51).
class CategoryRepository {
  const CategoryRepository(this._api);

  final ApiClient<ApiException> _api;

  Future<List<InventoryCategory>> all({CancelToken? cancelToken}) =>
      _api.runRetrying(() => CategoriesRequest(cancelToken: cancelToken));

  Future<void> create(String name, CategoryType type) =>
      _api.run(CreateCategoryRequest(name, type));

  Future<void> update(String id, String name, CategoryType type) =>
      _api.run(UpdateCategoryRequest(id, name, type));

  Future<void> delete(String id) => _api.run(DeleteCategoryRequest(id));
}
