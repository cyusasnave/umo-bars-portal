import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/features/clients/data/client_models.dart';
import 'package:umo_bars_portal/features/clients/data/client_requests.dart';

final clientRepositoryProvider = Provider<ClientRepository>(
  (ref) => ClientRepository(ref.watch(apiClientProvider)),
);

/// Clients' calls. Every method throws [ApiException] (or a
/// [FormatException] for an unreadable body).
///
/// Only the list is retried, and only after a connection error
/// ([ApiRun.runRetrying]). Saves and deletes are sent once: a lost answer
/// may still have changed the server (a create carries its form's [id], so
/// trying it again is safe).
class ClientRepository {
  const ClientRepository(this._api);

  final ApiClient<ApiException> _api;

  Future<List<Client>> all({CancelToken? cancelToken}) =>
      _api.runRetrying(() => ClientsRequest(cancelToken: cancelToken));

  /// The new client; null when the answer didn't carry it. [id] is the
  /// client's own id, the same on every try of one form.
  Future<Client?> create(ClientInput input, {String? id}) =>
      _api.run(CreateClientRequest(input, id: id));

  /// The saved client; null when the answer didn't carry it.
  Future<Client?> update(String id, ClientInput input) =>
      _api.run(UpdateClientRequest(id, input));

  Future<void> delete(String id) => _api.run(DeleteClientRequest(id));
}
