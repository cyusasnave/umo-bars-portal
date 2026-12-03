import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/features/staff/shared/data/staff_json.dart';

/// One node of GET /access/resource (Accept-Language: en). The API never
/// sends the parent: it is known only from the tree position, so a node
/// reached through [children] keeps [parentId] here.
@immutable
class ResourceNode {
  const ResourceNode({
    required this.id,
    required this.name,
    required this.alias,
    required this.ordering,
    this.typeId,
    this.typeName,
    this.policyTypeId,
    this.policyTypeName,
    this.iconUri,
    this.description,
    this.createdOn,
    this.parentId,
    this.children = const [],
  });

  factory ResourceNode.fromJson(JsonMap json, {String? parentId}) {
    final id = StaffJson.id(json['id']);
    final children = json['children'];
    final nodes = children is List
        ? [
            for (final c in children)
              ResourceNode.fromJson(asJsonMap(c), parentId: id),
          ]
        : <ResourceNode>[];
    nodes.sort(compareByOrdering);
    return ResourceNode(
      id: id,
      name: StaffJson.text(json['name']) ?? '',
      alias: StaffJson.text(json['alias']) ?? '#',
      ordering: StaffJson.integerOrNull(json['ordering']),
      typeId: StaffJson.idOf(json['type']),
      typeName: StaffJson.nameOf(json['type']),
      policyTypeId: StaffJson.idOf(json['policyType']),
      policyTypeName: StaffJson.nameOf(json['policyType']),
      iconUri: StaffJson.text(json['iconUri']),
      description: StaffJson.text(json['description']),
      createdOn: StaffJson.wallClock(json['createdOn']),
      parentId: parentId,
      children: List.unmodifiable(nodes),
    );
  }

  final String id;
  final String name;

  /// '#' means no link.
  final String alias;

  /// Null sorts last.
  final int? ordering;
  final String? typeId;
  final String? typeName;

  /// 'role' or 'user'.
  final String? policyTypeId;

  /// 'Role policy' / 'User policy'.
  final String? policyTypeName;

  /// An Iconify name, shown as text.
  final String? iconUri;
  final String? description;
  final DateTime? createdOn;
  final String? parentId;
  final List<ResourceNode> children;

  bool get hasLink => alias.trim().isNotEmpty && alias.trim() != '#';

  /// Every node under this one, depth first.
  Iterable<ResourceNode> get descendants sync* {
    for (final c in children) {
      yield c;
      yield* c.descendants;
    }
  }

  /// Ordering ascending, nulls last (critic 61).
  static int compareByOrdering(ResourceNode a, ResourceNode b) {
    final x = a.ordering;
    final y = b.ordering;
    if (x == null && y == null) return 0;
    if (x == null) return 1;
    if (y == null) return -1;
    return x.compareTo(y);
  }
}

/// The policy type ids authz compares.
abstract final class PolicyTypeIds {
  static const role = 'role';
  static const user = 'user';
}

/// A scope from GET /access/scope/resource/{id}: global scopes have no
/// [resourceId]; a permission type is a scope WITH one.
@immutable
class StaffScope {
  const StaffScope({
    required this.id,
    required this.name,
    this.description,
    this.resourceId,
  });

  factory StaffScope.fromJson(JsonMap json) {
    final resource = json['resource'];
    return StaffScope(
      id: StaffJson.id(json['id']),
      name: StaffJson.text(json['name']) ?? '',
      description: StaffJson.text(json['description']),
      resourceId: resource is Map ? StaffJson.text(resource['id']) : null,
    );
  }

  final String id;

  /// 'READ', 'COMPLETE_PENDING_PURCHASES'.
  final String name;
  final String? description;
  final String? resourceId;

  bool get isPermissionType => resourceId != null;
}

/// A role from GET /auth/role (Switch policy type subjects).
@immutable
class StaffRole {
  const StaffRole({required this.id, required this.name});

  factory StaffRole.fromJson(JsonMap json) => StaffRole(
    id: StaffJson.id(json['id']),
    name: StaffJson.text(json['name']) ?? '',
  );

  final String id;
  final String name;
}

/// The body of POST /access/resource and PUT /access/resource/{id}. PUT is a
/// full replace: always send the tree parent as [parentId] (or the resource
/// becomes a root); [policyTypeId] is sent on create only.
@immutable
class ResourceInput {
  const ResourceInput({
    required this.name,
    required this.alias,
    required this.ordering,
    required this.typeId,
    this.description,
    this.iconUri,
    this.parentId,
    this.policyTypeId,
  });

  final String name;
  final String alias;
  final int ordering;
  final String typeId;
  final String? description;
  final String? iconUri;
  final String? parentId;
  final String? policyTypeId;

  JsonMap toCreateJson() => {
    ..._common(),
    'policyTypeId': policyTypeId,
    'permissions': const <Object>[],
  };

  JsonMap toUpdateJson() => _common();

  JsonMap _common() => {
    'name': name.trim(),
    'alias': alias.trim(),
    'ordering': ordering,
    'typeId': typeId,
    if (description != null && description!.trim().isNotEmpty)
      'description': description!.trim(),
    if (iconUri != null && iconUri!.trim().isNotEmpty)
      'iconUri': iconUri!.trim(),
    if (parentId != null && parentId!.isNotEmpty) 'parentId': parentId,
  };
}

/// One grant of Switch policy type: a role or user id and a scope id.
@immutable
class PermissionGrant {
  const PermissionGrant({required this.subjectId, required this.scopeId});

  final String subjectId;
  final String scopeId;

  JsonMap toJson() => {'subjectId': subjectId, 'scopeId': scopeId};
}
