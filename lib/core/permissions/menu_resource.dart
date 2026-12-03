import 'package:umo_bars_portal/core/api/envelope.dart';

abstract final class Scope {
  static const read = 'READ';
  static const create = 'CREATE';
  static const update = 'UPDATE';
  static const delete = 'DELETE';
  static const export = 'EXPORT';
  static const viewActivityLogs = 'VIEW_ACTIVITY_LOGS';
  static const lockAndUnlock = 'LOCK_AND_UNLOCK_ACCOUNTS';
  static const addPermission = 'ADD_PERMISSION';
  static const removePermission = 'REMOVE_PERMISSION';
  static const manageUiElements = 'MANAGE_UI_ELEMENTS';
}

/// One node of GET /access/resource/type/MENU.
class MenuResource {
  const MenuResource({
    required this.name,
    required this.alias,
    required this.isLabel,
    required this.grantedScopes,
    required this.children,
  });

  factory MenuResource.fromJson(JsonMap json) {
    final type = asJsonMap(json['type']);
    final scopes = json['grantedScopes'];
    final children = json['children'];
    return MenuResource(
      name: '${json['name'] ?? ''}',
      alias: '${json['alias'] ?? '#'}',
      isLabel: type['name'] == 'LABEL',
      grantedScopes: scopes is List
          ? scopes.map((s) => '$s'.toUpperCase()).toSet()
          : const {},
      children: children is List
          ? children
                .map((c) => MenuResource.fromJson(asJsonMap(c)))
                .toList(growable: false)
          : const [],
    );
  }

  final String name;

  /// The portal route this item opens, e.g. `/inventory/products`, or `#`.
  final String alias;
  final bool isLabel;
  final Set<String> grantedScopes;
  final List<MenuResource> children;

  bool get canRead => grantedScopes.contains(Scope.read) || alias == '/dashboard';

  Iterable<MenuResource> get flattened sync* {
    yield this;
    for (final child in children) {
      yield* child.flattened;
    }
  }
}

class MenuTree {
  const MenuTree(this.roots);

  final List<MenuResource> roots;

  Iterable<MenuResource> get all => roots.expand((r) => r.flattened);

  bool canRead(String alias) => all.any((r) => r.alias == alias && r.canRead);

  /// True when any readable route starts with [prefix] (e.g. `/administration`).
  bool canReadUnder(String prefix) =>
      all.any((r) => r.alias.startsWith(prefix) && r.canRead);

  // ---- Administration (M7) ----

  /// True when [alias] is readable and so is every menu above it, `#`
  /// parents included, as the portal sidebar decides (critic 33).
  bool canReadPath(String alias) {
    bool walk(MenuResource node) {
      if (!node.canRead) return false;
      if (node.alias == alias) return true;
      return node.children.any(walk);
    }

    return roots.any(walk);
  }

  /// True when [canReadPath] holds for any of [aliases].
  bool canReadAnyPath(Iterable<String> aliases) => aliases.any(canReadPath);
}
