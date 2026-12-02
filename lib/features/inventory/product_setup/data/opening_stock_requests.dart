import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';

/// One variant's opening stock: `{variantId, quantity, unitCost}`.
typedef VariantOpeningStock = ({String variantId, num quantity, num unitCost});

Map<String, Object?> _variantJson(VariantOpeningStock v) => {
  'variantId': v.variantId,
  'quantity': v.quantity,
  'unitCost': v.unitCost,
};

/// POST /core/product/standard/opening-stock: a fixed stock item sends
/// [quantity]; a portion product sends [count] (`{fullUnits,
/// openContainers}`). Set once: 409 "already been recorded".
class SetOpeningStockRequest extends ApiRequest<String?> {
  SetOpeningStockRequest({
    required String productId,
    required num unitCost,
    num? quantity,
    Map<String, Object?>? count,
  }) : super(
         path: '/core/product/standard/opening-stock',
         method: HttpMethod.post,
         body: {
           'productId': productId,
           'quantity': ?quantity,
           'count': ?count,
           'unitCost': unitCost,
         },
         decoder: decodeAck,
       );
}

/// POST /core/product/standard/multi-price/opening-stock: the first opening
/// stock of a variable product, every variant at once.
class SetVariantsOpeningStockRequest extends ApiRequest<String?> {
  SetVariantsOpeningStockRequest({
    required String productId,
    required List<VariantOpeningStock> variants,
  }) : super(
         path: '/core/product/standard/multi-price/opening-stock',
         method: HttpMethod.post,
         body: {
           'productId': productId,
           'variants': [for (final v in variants) _variantJson(v)],
         },
         decoder: decodeAck,
       );
}

/// POST /core/product/{id}/multi-price/opening-stock with a bare array: the
/// variants added later to a product that already has some opening stock.
class SetNewVariantsOpeningStockRequest extends ApiRequest<String?> {
  SetNewVariantsOpeningStockRequest({
    required String productId,
    required List<VariantOpeningStock> variants,
  }) : super(
         path:
             '/core/product/${Uri.encodeComponent(productId)}'
             '/multi-price/opening-stock',
         method: HttpMethod.post,
         body: [for (final v in variants) _variantJson(v)],
         decoder: decodeAck,
       );
}

final openingStockRepositoryProvider = Provider<OpeningStockRepository>(
  (ref) => OpeningStockRepository(ref.watch(apiClientProvider)),
);

/// Opening stock writes. Sent once each ([ApiRun.run]): the server keeps no
/// client id, so a lost answer is never retried on its own (critic 51).
class OpeningStockRepository {
  const OpeningStockRepository(this._api);

  final ApiClient<ApiException> _api;

  Future<void> setQuantity(String productId, num quantity, num unitCost) =>
      _api.run(
        SetOpeningStockRequest(
          productId: productId,
          quantity: quantity,
          unitCost: unitCost,
        ),
      );

  Future<void> setCount(
    String productId,
    Map<String, Object?> count,
    num unitCost,
  ) => _api.run(
    SetOpeningStockRequest(
      productId: productId,
      count: count,
      unitCost: unitCost,
    ),
  );

  Future<void> setVariants(
    String productId,
    List<VariantOpeningStock> variants, {
    required bool firstTime,
  }) => _api.run(
    firstTime
        ? SetVariantsOpeningStockRequest(
            productId: productId,
            variants: variants,
          )
        : SetNewVariantsOpeningStockRequest(
            productId: productId,
            variants: variants,
          ),
  );
}
