import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';

const _sizes = '/core/configuration/portion-sizes';

String _one(String id) => '$_sizes/${Uri.encodeComponent(id)}';

/// One portion size as sent (the portal's body): FIXED carries `sizeMl`
/// (null while unmeasured), SHARE `shareParts`; WHOLE only renames.
typedef PortionSizeInput = ({
  String name,
  PortionMeasure measure,
  num? sizeMl,
  int? shareParts,
  bool addToNewProducts,
});

Map<String, Object?> _body(PortionSizeInput input) => {
  'name': input.name.trim(),
  'measureType': input.measure.wire,
  'sizeMl': input.measure == PortionMeasure.fixed ? input.sizeMl : null,
  'shareParts': input.measure == PortionMeasure.share ? input.shareParts : null,
  'addToNewProducts': input.addToNewProducts,
};

/// POST /core/configuration/portion-sizes. 409 for a taken name.
class CreatePortionSizeRequest extends ApiRequest<String?> {
  CreatePortionSizeRequest(PortionSizeInput input)
    : super(
        path: _sizes,
        method: HttpMethod.post,
        body: _body(input),
        decoder: decodeAck,
      );
}

/// PUT /core/configuration/portion-sizes/{id}; linked products follow the
/// new measure (their stock stays).
class UpdatePortionSizeRequest extends ApiRequest<String?> {
  UpdatePortionSizeRequest(String id, PortionSizeInput input)
    : super(
        path: _one(id),
        method: HttpMethod.put,
        body: _body(input),
        decoder: decodeAck,
      );
}

/// DELETE /core/configuration/portion-sizes/{id}; linked products keep
/// their portion. The whole bottle can't be deleted.
class DeletePortionSizeRequest extends ApiRequest<String?> {
  DeletePortionSizeRequest(String id)
    : super(path: _one(id), method: HttpMethod.delete, decoder: decodeAck);
}

final portionSizeRepositoryProvider = Provider<PortionSizeRepository>(
  (ref) => PortionSizeRepository(ref.watch(apiClientProvider)),
);

/// Portion size writes, each sent once (the list read is the shared
/// `ProductRepository.portionSizes`).
class PortionSizeRepository {
  const PortionSizeRepository(this._api);

  final ApiClient<ApiException> _api;

  Future<void> create(PortionSizeInput input) =>
      _api.run(CreatePortionSizeRequest(input));

  Future<void> update(String id, PortionSizeInput input) =>
      _api.run(UpdatePortionSizeRequest(id, input));

  Future<void> delete(String id) => _api.run(DeletePortionSizeRequest(id));
}
