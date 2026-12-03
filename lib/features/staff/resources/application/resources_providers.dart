import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/permissions_providers.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/staff/shared/application/staff_lookups.dart';
import 'package:umo_bars_portal/features/staff/shared/data/access_requests.dart';
import 'package:umo_bars_portal/features/staff/shared/data/admin_requests.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart'
    show StaffLookup;
import 'package:umo_bars_portal/features/staff/shared/domain/staff_dates.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_text.dart';

/// The Resources search, trimmed; empty for none. Forgotten for another
/// staff user.
final resourcesSearchProvider = NotifierProvider<ResourcesSearch, String>(
  ResourcesSearch.new,
);

class ResourcesSearch extends Notifier<String> {
  @override
  String build() {
    ref.watch(staffScopeProvider);
    return '';
  }

  void set(String query) {
    final trimmed = query.trim();
    if (trimmed != state) state = trimmed;
  }
}

/// The whole resource tree for the search and Date added period: one
/// unpaged GET /access/resource in English (critic 28, 61). A new search or
/// period keeps the rows on screen (dimmed) until the answer arrives, and
/// cancels the call before it.
final resourceTreeProvider = FutureProvider.autoDispose<List<ResourceNode>>((
  ref,
) {
  final scope = ref.watch(staffScopeProvider);
  if (scope == null) return Completer<List<ResourceNode>>().future;
  final search = ref.watch(resourcesSearchProvider);
  final period = ref.watch(
    staffPeriodProvider(StaffPeriods.resourcesDateAdded),
  );
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  return ref
      .read(staffAccessRepositoryProvider)
      .tree(search: search, period: period, cancelToken: cancel);
}, retry: noProviderRetry);

/// After any resource write: the tree, the viewer's MENU tree and every
/// route's scopes load again (the viewer may have gained or lost access).
void resourcesChanged(ProviderContainer container) {
  container
    ..invalidate(resourceTreeProvider)
    ..invalidate(staffResourceIndexProvider)
    ..invalidate(menuTreeProvider)
    ..invalidate(routeScopesProvider);
}

/// The whole tree (no search, no period). While a search or period filters
/// the tree on screen, the server returns a matching child under a parent
/// that doesn't match as a top-level row: its real parent, children and
/// ordering come from here (critic 61: a PUT keeps the real parent).
final staffResourceIndexProvider = FutureProvider.autoDispose<ResourceIndex>((
  ref,
) async {
  final scope = ref.watch(staffScopeProvider);
  if (scope == null) return Completer<ResourceIndex>().future;
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  final roots = await ref
      .read(staffAccessRepositoryProvider)
      .tree(cancelToken: cancel);
  return ResourceIndex(roots);
}, retry: noProviderRetry);

/// One resource from the whole tree (no search, no period), for a screen
/// opened without its node (a deep link). Null when it no longer exists.
final staffResourceNodeProvider = FutureProvider.autoDispose
    .family<ResourceNode?, String>((ref, resourceId) async {
      final scope = ref.watch(staffScopeProvider);
      if (scope == null) return Completer<ResourceNode?>().future;
      final cancel = CancelToken();
      ref.onDispose(cancel.cancel);
      final roots = await ref
          .read(staffAccessRepositoryProvider)
          .tree(cancelToken: cancel);
      return ResourceIndex(roots)[resourceId];
    }, retry: noProviderRetry);

/// GET /access/scope/resource/{id}: the global scopes and the resource's
/// own (its permission types), in API order.
final staffResourceScopesProvider = FutureProvider.autoDispose
    .family<List<StaffScope>, String>((ref, resourceId) {
      final scope = ref.watch(staffScopeProvider);
      if (scope == null) return Completer<List<StaffScope>>().future;
      final cancel = CancelToken();
      ref.onDispose(cancel.cancel);
      return ref
          .read(staffAccessRepositoryProvider)
          .scopes(resourceId, cancelToken: cancel);
    }, retry: noProviderRetry);

/// Switch policy type's role subjects (GET /auth/role).
final staffRolesProvider = staffLookup<List<StaffRole>>(
  (ref, cancel) =>
      ref.read(staffAccessRepositoryProvider).roles(cancelToken: cancel),
);

/// Switch policy type's user subjects: every page of /administration/user
/// (pickers load every page).
final staffAllUsersProvider = staffLookup<List<StaffUser>>((ref, cancel) async {
  final repository = ref.read(staffAdminRepositoryProvider);
  final users = <StaffUser>[];
  for (var page = 1; page <= _maxUserPages; page++) {
    final result = await repository.users(
      page: page,
      size: 100,
      cancelToken: cancel,
    );
    users.addAll(result.items);
    if (!result.hasMore || result.items.isEmpty) break;
  }
  return List.unmodifiable(users);
});

const _maxUserPages = 100;

/// Role-based when the type's id or name says ROLE, user-based when it says
/// USER (portal lib/permissions/policy-type.ts); never by fixed ids.
bool isRolePolicy(String id, String? name) =>
    '$id ${name ?? ''}'.toUpperCase().contains('ROLE');

bool isUserPolicy(String id, String? name) =>
    '$id ${name ?? ''}'.toUpperCase().contains('USER');

/// A lookup name or API name for display ('MENU' → 'Menu', 'Role policy').
String lookupLabel(String? name, String fallback) {
  final label = enumLabel(name);
  return label.isEmpty ? fallback : label;
}

/// The resource's policy type as shown on its chip and sheet.
String policyLabel(ResourceNode node, [List<StaffLookup>? types]) {
  final id = node.policyTypeId ?? '';
  final name =
      node.policyTypeName ??
      types?.where((t) => t.id == id).map((t) => t.name).firstOrNull;
  return lookupLabel(name, id);
}

/// The resource's type ('Menu', 'Label', 'Text field').
String typeLabel(ResourceNode node) => lookupLabel(node.typeName, '');

/// '#' (or nothing) means no link.
String aliasLabel(AppLocalizations l10n, ResourceNode node) =>
    node.hasLink ? node.alias.trim() : l10n.staffResourceNoLink;

/// '{Type} · {alias}', plus ' · {n} children' with [children].
String resourceMeta(
  AppLocalizations l10n,
  ResourceNode node, {
  bool children = false,
}) {
  final type = typeLabel(node);
  return [
    if (type.isNotEmpty) type,
    aliasLabel(l10n, node),
    if (children && node.children.isNotEmpty)
      l10n.staffResourceChildren(node.children.length),
  ].join(' · ');
}

/// Where each node of a tree sits: its parent and its top-level ancestor.
class ResourceIndex {
  ResourceIndex(List<ResourceNode> roots) {
    void visit(ResourceNode node, ResourceNode? parent, ResourceNode top) {
      _byId[node.id] = node;
      if (parent != null) _parent[node.id] = parent;
      _top[node.id] = top;
      for (final child in node.children) {
        visit(child, node, top);
      }
    }

    for (final root in roots) {
      visit(root, null, root);
    }
  }

  final _byId = <String, ResourceNode>{};
  final _parent = <String, ResourceNode>{};
  final _top = <String, ResourceNode>{};

  /// Every node shown, at every level.
  int get count => _byId.length;

  ResourceNode? operator [](String id) => _byId[id];

  ResourceNode? parentOf(String id) => _parent[id];

  ResourceNode? topOf(String id) => _top[id];
}
