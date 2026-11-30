import 'dart:collection';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/permissions/menu_resource.dart';
import 'package:umo_bars_portal/core/permissions/permissions_requests.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';

/// Whose permissions these are: the signed-in user in their active business
/// (none for some staff). The server answers for whoever is signed in, on
/// the business active there, so a menu or scopes loaded for one owner are
/// never shown to another.
typedef PermissionsOwner = ({String userId, String? businessId});

PermissionsOwner? permissionsOwnerOf(String? userId, String? businessId) {
  if (userId == null || userId.isEmpty) return null;
  return (
    userId: userId,
    businessId: businessId == null || businessId.isEmpty ? null : businessId,
  );
}

/// The owner on screen now; null without a signed-in user. It holds through
/// Lock now, so unlocking reuses what was loaded.
final permissionsOwnerProvider = Provider<PermissionsOwner?>(
  (ref) => ref.watch(
    sessionControllerProvider.select(
      (s) => permissionsOwnerOf(s.user?.id, s.config?.activeBusiness?.id),
    ),
  ),
);

/// The menu, per owner. The session loads the new owner's before Home opens
/// (the tab set comes from it) and fetches it again whenever that owner
/// becomes current, so a reload keeps showing only the same owner's menu.
final menuTreeProvider = FutureProvider.family<MenuTree, PermissionsOwner>((
  ref,
  owner,
) async {
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  return ref.watch(apiClientProvider).run(GetMenuRequest(cancelToken: cancel));
});

/// A route's scopes and the owner they were loaded for.
class RouteScopes extends UnmodifiableSetView<String> {
  RouteScopes(this.owner, super.source);

  final PermissionsOwner? owner;

  /// True only for [current]'s own scopes: while another owner's are being
  /// replaced, nothing is granted.
  bool allows(String scope, PermissionsOwner? current) =>
      current != null && owner == current && contains(scope);
}

/// Scopes for a portal route. Fetched again by itself when the owner changes
/// (sign-in, a business switch); while that runs, the value still held is the
/// previous owner's, so check it with [RouteScopes.allows].
final routeScopesProvider = FutureProvider.family<RouteScopes, String>((
  ref,
  alias,
) async {
  final owner = ref.watch(permissionsOwnerProvider);
  if (owner == null) return RouteScopes(null, const {});
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  final scopes = await ref
      .watch(apiClientProvider)
      .run(GetRouteScopesRequest(alias: alias, cancelToken: cancel));
  return RouteScopes(owner, scopes);
});

/// Shows [child] only when the route grants [scope] to the user and business
/// on screen; actions without it are left out, never shown disabled. Hidden
/// while the scopes load for a new owner or after they failed.
class Can extends ConsumerWidget {
  const Can({
    super.key,
    required this.route,
    required this.scope,
    required this.child,
  });

  final String route;
  final String scope;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owner = ref.watch(permissionsOwnerProvider);
    final scopes = ref.watch(routeScopesProvider(route));
    final granted =
        !scopes.hasError && (scopes.value?.allows(scope, owner) ?? false);
    return granted ? child : const SizedBox.shrink();
  }
}
