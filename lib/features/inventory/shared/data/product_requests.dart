import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';

/// GET /core/product/{id}[?onlyVariantsWithOpeningStock=true]: the whole
/// product with its variants and promotion items. 404 once deleted, 403 for
/// another business's.
class ProductRequest extends ApiRequest<Product> {
  ProductRequest(
    String id, {
    bool onlyVariantsWithOpeningStock = false,
    super.cancelToken,
  }) : super(
         path: '/core/product/${Uri.encodeComponent(id)}',
         method: HttpMethod.get,
         queryParameters: onlyVariantsWithOpeningStock
             ? const {'onlyVariantsWithOpeningStock': 'true'}
             : null,
         decoder: (body) => decodeObject(body, Product.fromJson),
       );
}

/// GET /core/product/selection, unpaged: every stock item with opening
/// stock (for sale or not), each with only its variants that have opening
/// stock. In no fixed order. The phone searches and scan-matches it.
class ProductSelectionRequest extends ApiRequest<List<Product>> {
  ProductSelectionRequest({super.cancelToken})
    : super(
        path: '/core/product/selection',
        method: HttpMethod.get,
        decoder: (body) => decodeList(body, Product.fromJson),
      );
}

/// GET /core/product/selection/combo-items, unpaged: every made-to-order
/// product and every stock item with opening stock (never a promotion).
class ComboItemsRequest extends ApiRequest<List<Product>> {
  ComboItemsRequest({super.cancelToken})
    : super(
        path: '/core/product/selection/combo-items',
        method: HttpMethod.get,
        decoder: (body) => decodeList(body, Product.fromJson),
      );
}

/// GET /core/product-unit/base: the seeded units, in no fixed order.
class BaseUnitsRequest extends ApiRequest<List<ProductUnit>> {
  BaseUnitsRequest({super.cancelToken})
    : super(
        path: '/core/product-unit/base',
        method: HttpMethod.get,
        decoder: (body) => decodeList(body, ProductUnit.fromJson),
      );
}

/// GET /core/configuration/portion-sizes: every portion size, Full bottle
/// last. The first call for a business creates the four defaults.
class PortionSizesRequest extends ApiRequest<List<PortionSize>> {
  PortionSizesRequest({super.cancelToken})
    : super(
        path: '/core/configuration/portion-sizes',
        method: HttpMethod.get,
        decoder: (body) => decodeList(body, PortionSize.fromJson),
      );
}
