import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/clients/data/client_models.dart';
import 'package:umo_bars_portal/features/clients/data/client_repository.dart';
import 'package:umo_bars_portal/features/clients/domain/client_rules.dart';

/// Every client of the active business, A–Z, read once unpaged and searched
/// on the phone. Fetched again on pull to refresh, after a save or delete,
/// and when the business changes (back to the skeleton). Nothing is kept
/// once Clients closes.
final clientsProvider =
    NotifierProvider.autoDispose<ClientsNotifier, ClientsState>(
      ClientsNotifier.new,
    );

@immutable
class ClientsState {
  const ClientsState({
    this.businessId,
    this.clients,
    this.loading = false,
    this.error,
  });

  /// The business [clients] belong to; null while a switch runs.
  final String? businessId;

  /// A–Z; null until the first list for [businessId] arrives.
  final List<Client>? clients;

  /// A load is out (first load, Try again or pull to refresh).
  final bool loading;

  /// The last failed load; cleared when a load starts or lands.
  final Object? error;

  bool get showSkeleton => clients == null && (loading || error == null);

  /// The offline or error card (no rows to keep).
  bool get showError => clients == null && !loading && error != null;

  /// A refresh failed with rows on screen: they stay, under a notice.
  Object? get refreshError => clients == null ? null : error;

  ClientsState _copy({
    List<Client>? clients,
    bool? loading,
    Object? error,
    bool clearError = false,
  }) => ClientsState(
    businessId: businessId,
    clients: clients ?? this.clients,
    loading: loading ?? this.loading,
    error: clearError ? null : error ?? this.error,
  );
}

class ClientsNotifier extends Notifier<ClientsState> {
  int _epoch = 0;
  CancelToken? _cancel;

  @override
  ClientsState build() {
    final businessId = ref.watch(activeBusinessIdProvider);
    ref.onDispose(() {
      _epoch++;
      _cancel?.cancel();
    });
    if (businessId == null) return const ClientsState(loading: true);
    unawaited(_load(businessId, quiet: false));
    return ClientsState(businessId: businessId, loading: true);
  }

  /// Pull to refresh and Try again: rows on screen stay until the new list
  /// lands; a failure keeps them under a notice.
  Future<void> refresh() {
    final businessId = state.businessId;
    if (businessId == null) return Future.value();
    state = state._copy(loading: true, clearError: true);
    return _load(businessId, quiet: false);
  }

  /// After a save or delete: reads the list again without showing a load or
  /// a failure (the change is already on screen). A no-op once Clients has
  /// closed.
  void refetchQuietly() {
    if (!ref.mounted) return;
    final businessId = state.businessId;
    if (businessId == null) return;
    // Taking over a first load, Try again or pull to refresh keeps its
    // failure visible (the error card, or the notice over the rows).
    unawaited(
      _load(businessId, quiet: state.clients != null && !state.loading),
    );
  }

  /// A saved client: replaced in place, or added in its A–Z place.
  void upsert(Client client) {
    if (!ref.mounted) return;
    final clients = state.clients;
    if (clients == null) return;
    state = state._copy(
      clients: sortClients([
        for (final c in clients)
          if (c.id != client.id) c,
        client,
      ]),
    );
  }

  void remove(String id) {
    if (!ref.mounted) return;
    final clients = state.clients;
    if (clients == null || clients.every((c) => c.id != id)) return;
    state = state._copy(
      clients: [
        for (final c in clients)
          if (c.id != id) c,
      ],
    );
  }

  Future<void> _load(String businessId, {required bool quiet}) async {
    final epoch = ++_epoch;
    _cancel?.cancel();
    final cancel = _cancel = CancelToken();
    try {
      final clients = await ref
          .read(clientRepositoryProvider)
          .all(cancelToken: cancel);
      if (!_current(epoch)) return;
      state = ClientsState(
        businessId: businessId,
        clients: sortClients(clients),
      );
    } catch (error) {
      if (!_current(epoch)) return;
      state = quiet
          ? state._copy(loading: false)
          : state._copy(loading: false, error: error);
    }
  }

  bool _current(int epoch) => ref.mounted && epoch == _epoch;
}
