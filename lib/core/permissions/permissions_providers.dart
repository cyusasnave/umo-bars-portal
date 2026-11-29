import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/permissions/menu_resource.dart';
import 'package:umo_bars_portal/core/permissions/permissions_requests.dart';

part 'permissions_providers.g.dart';

/// Fetched once after sign-in; the tab set is fixed from it for the session.
@Riverpod(keepAlive: true)
Future<MenuTree> menuTree(Ref ref) async {
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  return ref.watch(apiClientProvider).run(GetMenuRequest(cancelToken: cancel));
}

/// Scopes for a portal route, cached for the session.
@Riverpod(keepAlive: true)
Future<Set<String>> routeScopes(Ref ref, String alias) async {
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  return ref
      .watch(apiClientProvider)
      .run(GetRouteScopesRequest(alias: alias, cancelToken: cancel));
}

/// Shows [child] only when the route grants [scope]; actions without it are
/// left out, never shown disabled.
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
    final scopes = ref.watch(routeScopesProvider(route)).value ?? const {};
    return scopes.contains(scope) ? child : const SizedBox.shrink();
  }
}
