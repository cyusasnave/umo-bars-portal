import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/permissions/menu_resource.dart';
import 'package:umo_bars_portal/core/permissions/permissions_providers.dart';

/// A portal route and the scope a button or screen needs on it.
typedef Gate = ({String route, String scope});

/// True when [Gate.route] grants [Gate.scope]; null, which hides the action
/// (fail closed), while the scopes load or after they failed. Actions without
/// their scope are left out, never shown disabled.
///
/// ```dart
/// if (ref.watch(allowsProvider(OrdersGates.export)) == true) ExportButton()
/// ```
final allowsProvider = NotifierProvider.autoDispose.family<Allows, bool?, Gate>(
  Allows.new,
);

class Allows extends Notifier<bool?> {
  Allows(this.gate);

  final Gate gate;

  @override
  bool? build() {
    final scopes = ref.watch(routeScopesProvider(gate.route));
    if (scopes.hasError) return null;
    // While the scopes reload after a business switch, a gate that already
    // answered keeps its answer. A new one (a screen just opened, maybe for
    // another user) never trusts the value still being replaced.
    if (scopes.isLoading) return stateOrNull;
    return scopes.value?.contains(gate.scope);
  }
}

/// What gates Orders and Clients (the portal's aliases). Core checks no
/// scopes, so hiding the action and guarding the route are the only
/// protection.
abstract final class OrdersGates {
  /// The Inventory row, the route, Home's Open tabs and its count, all three
  /// tabs.
  static const Gate orders = (route: '/orders', scope: Scope.read);

  /// Export, only while the current list has a row.
  static const Gate export = (route: '/orders', scope: Scope.export);

  /// The Clients button and route.
  static const Gate clients = (route: '/orders/clients', scope: Scope.read);

  /// "+ New client".
  static const Gate clientCreate = (
    route: '/orders/clients',
    scope: Scope.create,
  );

  /// Edit client (never for a system-generated client).
  static const Gate clientUpdate = (
    route: '/orders/clients',
    scope: Scope.update,
  );

  /// Delete client (never for a system-generated client).
  static const Gate clientDelete = (
    route: '/orders/clients',
    scope: Scope.delete,
  );
}
