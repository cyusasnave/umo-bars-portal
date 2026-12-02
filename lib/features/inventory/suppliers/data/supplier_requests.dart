import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';

const _suppliers = '/core/supplier';

String _one(String id) => '$_suppliers/${Uri.encodeComponent(id)}';

Supplier? _decodeSaved(Object? body) {
  final supplier = Supplier.fromJson(asJsonMap(envelopeData(body)));
  return supplier.id.isEmpty ? null : supplier;
}

/// The body of POST /core/supplier and PUT /core/supplier/{id}. PUT replaces
/// every field, so all five keys are always sent, null when blank.
@immutable
class SupplierInput {
  const SupplierInput({
    required this.name,
    required this.phone,
    this.tin,
    this.email,
    this.address,
  });

  final String name;

  /// Spaces and hyphens removed.
  final String phone;
  final String? tin;
  final String? email;
  final String? address;

  JsonMap toJson() => {
    'name': name,
    'phone': phone,
    'tin': tin,
    'email': email,
    'address': address,
  };

  /// What is shown when a save answered without a readable supplier.
  Supplier toSupplier(String id) => Supplier(
    id: id,
    name: name,
    phone: phone,
    tin: tin,
    email: email,
    address: address,
  );
}

/// GET /core/supplier?page&size[&search]: newest first; the paged search
/// covers name, phone, email and TIN. Page and size must both be sent, or
/// the server answers every supplier unpaged.
class SuppliersPageRequest extends ApiRequest<Paged<Supplier>> {
  SuppliersPageRequest({
    required int page,
    required int size,
    String? search,
    super.cancelToken,
  }) : super(
         path: _suppliers,
         method: HttpMethod.get,
         queryParameters: {
           'page': page < 1 ? 1 : page,
           'size': size < 1 ? 1 : size,
           if (search != null && search.trim().isNotEmpty)
             'search': search.trim(),
         },
         decoder: (body) => Paged.fromJson(body, Supplier.fromJson),
       );
}

/// POST /core/supplier. The server has no client id to dedupe on.
class CreateSupplierRequest extends ApiRequest<Supplier?> {
  CreateSupplierRequest(SupplierInput input)
    : super(
        path: _suppliers,
        method: HttpMethod.post,
        body: input.toJson(),
        decoder: _decodeSaved,
      );
}

/// PUT /core/supplier/{id}: an omitted optional field would be cleared.
class UpdateSupplierRequest extends ApiRequest<Supplier?> {
  UpdateSupplierRequest(String id, SupplierInput input)
    : super(
        path: _one(id),
        method: HttpMethod.put,
        body: input.toJson(),
        decoder: _decodeSaved,
      );
}

/// DELETE /core/supplier/{id}: a soft delete; purchases keep the name.
class DeleteSupplierRequest extends ApiRequest<String?> {
  DeleteSupplierRequest(String id)
    : super(path: _one(id), method: HttpMethod.delete, decoder: decodeAck);
}

final supplierRepositoryProvider = Provider<SupplierRepository>(
  (ref) => SupplierRepository(ref.watch(apiClientProvider)),
);

/// Suppliers' calls; each throws [ApiException]. Only the list retries after
/// a connection error: a create has no id the server could dedupe on, so a
/// lost answer plus a retry would make two suppliers.
class SupplierRepository {
  const SupplierRepository(this._api);

  final ApiClient<ApiException> _api;

  Future<Paged<Supplier>> page({
    required int page,
    required int size,
    String? search,
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => SuppliersPageRequest(
      page: page,
      size: size,
      search: search,
      cancelToken: cancelToken,
    ),
  );

  Future<Supplier?> create(SupplierInput input) =>
      _api.run(CreateSupplierRequest(input));

  Future<Supplier?> update(String id, SupplierInput input) =>
      _api.run(UpdateSupplierRequest(id, input));

  Future<void> delete(String id) => _api.run(DeleteSupplierRequest(id));
}
