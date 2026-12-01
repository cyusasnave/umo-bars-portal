import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/features/clients/data/client_models.dart';

const _clients = '/core/client';

String _one(String id) => '$_clients/${Uri.encodeComponent(id)}';

/// `data` must be the list (empty when the business has no clients); any
/// other body is a decoding failure ("Couldn't load"), never an empty list.
List<Client> _decodeClients(Object? body) {
  final data = envelopeData(body);
  if (data is! List) throw const FormatException('client: data is not a list');
  return [
    for (final item in data)
      if (Client.fromJson(asJsonMap(item)) case final client
          when client.id.isNotEmpty)
        client,
  ];
}

/// The saved client, or null when the answer carries none.
Client? _decodeSaved(Object? body) {
  final client = Client.fromJson(asJsonMap(envelopeData(body)));
  return client.id.isEmpty ? null : client;
}

/// GET /core/client without page or size: every client of the active
/// business, in no fixed order (the app sorts and searches on the phone).
class ClientsRequest extends ApiRequest<List<Client>> {
  ClientsRequest({super.cancelToken})
    : super(path: _clients, method: HttpMethod.get, decoder: _decodeClients);
}

/// POST /core/client; the server takes the business from the session. With
/// [id], a client already saved under it comes back unchanged (idempotent).
class CreateClientRequest extends ApiRequest<Client?> {
  CreateClientRequest(ClientInput input, {String? id})
    : super(
        path: _clients,
        method: HttpMethod.post,
        body: {...input.toJson(), 'id': ?id},
        decoder: _decodeSaved,
      );
}

/// PUT /core/client/{id}: replaces name, phone, email, address and tin.
class UpdateClientRequest extends ApiRequest<Client?> {
  UpdateClientRequest(String id, ClientInput input)
    : super(
        path: _one(id),
        method: HttpMethod.put,
        body: input.toJson(),
        decoder: _decodeSaved,
      );
}

/// DELETE /core/client/{id}: a soft delete; past sales keep the name.
class DeleteClientRequest extends ApiRequest<String?> {
  DeleteClientRequest(String id)
    : super(path: _one(id), method: HttpMethod.delete, decoder: decodeAck);
}
