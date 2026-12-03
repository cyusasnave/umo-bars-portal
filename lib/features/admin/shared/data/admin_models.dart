import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/permissions/menu_resource.dart';
import 'package:umo_bars_portal/features/admin/shared/domain/employee_rules.dart';

String _text(Object? value) => value == null ? '' : '$value'.trim();

String? _optional(Object? value) {
  final text = _text(value);
  return text.isEmpty ? null : text;
}

List<JsonMap> _maps(Object? value) => value is List
    ? value.map(asJsonMap).toList(growable: false)
    : const <JsonMap>[];

/// A role: the employee form's chips, Role permissions, the Assign sheet.
/// Names are user-made and never translated.
@immutable
class AdminRole {
  const AdminRole({required this.id, required this.name, this.description});

  factory AdminRole.fromJson(JsonMap json) => AdminRole(
    id: _text(json['id']),
    name: _text(json['name']),
    description: _optional(json['description']),
  );

  final String id;
  final String name;
  final String? description;

  @override
  bool operator ==(Object other) =>
      other is AdminRole &&
      other.id == id &&
      other.name == name &&
      other.description == description;

  @override
  int get hashCode => Object.hash(id, name, description);
}

/// One row of GET /administration/user. auth omits `role` when the user has
/// none, so [roles] is then empty.
@immutable
class Employee {
  const Employee({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.fullName = '',
    this.roles = const [],
    this.enabled = false,
    this.locked = false,
  });

  factory Employee.fromJson(JsonMap json) => Employee(
    id: _text(json['id']),
    firstName: _text(json['firstName']),
    lastName: _text(json['lastName']),
    fullName: _text(json['fullName']),
    phone: _text(json['username']),
    roles: _maps(json['role']).map(AdminRole.fromJson).toList(growable: false),
    enabled: json['accountEnabled'] == true,
    locked: json['accountLocked'] == true,
  );

  final String id;
  final String firstName;
  final String lastName;
  final String fullName;

  /// The `username`: the phone as stored ("0788123456"), or an email for
  /// accounts made without one.
  final String phone;
  final List<AdminRole> roles;

  /// `accountEnabled`: false until the employee has set a password
  /// ("Inactive").
  final bool enabled;

  /// `accountLocked`: after Lock, or auth's own lock after failed sign-ins.
  final bool locked;

  /// "First Last", else `fullName`, else the username.
  String get name {
    final both = '$firstName $lastName'.trim();
    if (both.isNotEmpty) return both;
    return fullName.isNotEmpty ? fullName : phone;
  }

  List<String> get roleNames =>
      roles.map((r) => r.name).toList(growable: false);

  Set<String> get roleIds => roles.map((r) => r.id).toSet();

  Employee copyWith({bool? locked}) => Employee(
    id: id,
    firstName: firstName,
    lastName: lastName,
    fullName: fullName,
    phone: phone,
    roles: roles,
    enabled: enabled,
    locked: locked ?? this.locked,
  );

  @override
  bool operator ==(Object other) =>
      other is Employee &&
      other.id == id &&
      other.firstName == firstName &&
      other.lastName == lastName &&
      other.fullName == fullName &&
      other.phone == phone &&
      listEquals(other.roles, roles) &&
      other.enabled == enabled &&
      other.locked == locked;

  @override
  int get hashCode => Object.hash(
    id,
    firstName,
    lastName,
    fullName,
    phone,
    Object.hashAll(roles),
    enabled,
    locked,
  );
}

/// What Update employee needs from GET /auth/user/{id}. Only these fields
/// are read: the response also carries the two-factor secret, which is
/// never kept (critic 66).
@immutable
class EmployeeDetail {
  const EmployeeDetail({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.email,
    required this.roleIds,
  });

  factory EmployeeDetail.fromJson(JsonMap json) => EmployeeDetail(
    id: _text(json['id']),
    firstName: _text(json['firstName']),
    lastName: _text(json['lastName']),
    phone: _text(json['username']),
    email: _text(json['email']),
    roleIds: _maps(json['role'])
        .map((r) => _text(r['id']))
        .where((id) => id.isNotEmpty)
        .toList(),
  );

  final String id;
  final String firstName;
  final String lastName;
  final String phone;

  /// Sent back unchanged: auth refuses a new email on a verified account.
  final String email;

  /// Every role the employee holds, including ones the viewer's role list
  /// hides.
  final List<String> roleIds;
}

/// The body of POST /administration/user and PATCH
/// /auth/user/update-basic-information/{id}. Build [username] with
/// [employeeUsername] and trim the names. A new employee gets the portal's
/// invented email ([employeeEmail]); there is no email field.
@immutable
class EmployeeInput {
  const EmployeeInput({
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.roleIds,
  });

  final String firstName;
  final String lastName;
  final String username;
  final List<String> roleIds;

  /// Timezone is left to the server (the creator's).
  JsonMap toCreateJson() => {
    'firstName': firstName,
    'lastName': lastName,
    'username': username,
    'email': employeeEmail(username),
    'roleId': roleIds,
  };

  /// [email] is the employee's current one. `tfaEnabled` is omitted, as on
  /// the portal, so the server turns two-factor off (reported).
  JsonMap toUpdateJson(String email) => {
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'username': username,
    'roleId': roleIds,
  };
}

/// Who a resource's permissions are given to: `policyType.id`.
enum AccessPolicy {
  role,
  user,

  /// Neither: nothing can be assigned (permNoPolicy).
  none;

  /// `'role'` / `'user'`; otherwise the portal's keyword rule on id + name.
  static AccessPolicy of(Object? policyType, {Object? id}) {
    final json = asJsonMap(policyType);
    final key = _text(id ?? json['id']).toLowerCase();
    if (key == 'role') return role;
    if (key == 'user') return user;
    final words = '$key ${_text(json['name'])}'.toUpperCase();
    if (words.contains('ROLE')) return role;
    if (words.contains('USER')) return user;
    return none;
  }
}

/// A node of GET /access/resource and GET /access/resource/role/{id}.
/// authz omits empty lists, so a leaf has no children and a node held on
/// nothing has no [grantedScopes].
@immutable
class AccessResource {
  const AccessResource({
    required this.id,
    required this.name,
    required this.alias,
    this.ordering = 0,
    this.typeName = '',
    this.policy = AccessPolicy.none,
    this.grantedScopes = const {},
    this.children = const [],
  });

  factory AccessResource.fromJson(JsonMap json) {
    final ordering = json['ordering'];
    final scopes = json['grantedScopes'];
    return AccessResource(
      id: _text(json['id']),
      name: _text(json['name']),
      alias: _optional(json['alias']) ?? '#',
      ordering: ordering is num
          ? ordering.toInt()
          : int.tryParse('${ordering ?? ''}') ?? 0,
      typeName: _text(asJsonMap(json['type'])['name']).toUpperCase(),
      policy: AccessPolicy.of(json['policyType']),
      grantedScopes: scopes is List
          ? scopes.map((s) => _text(s).toUpperCase()).toSet()
          : const {},
      children: sortByOrdering(
        _maps(json['children']).map(AccessResource.fromJson),
      ),
    );
  }

  final String id;

  /// Translated by the server (Accept-Language).
  final String name;

  /// The portal route, or `#` for a pure parent.
  final String alias;
  final int ordering;

  /// `type.name`: MENU, BUTTON, LABEL…
  final String typeName;
  final AccessPolicy policy;

  /// Upper-case scope names: the role's on a role tree, the viewer's on the
  /// catalog.
  final Set<String> grantedScopes;
  final List<AccessResource> children;

  bool get isLeaf => children.isEmpty;

  /// Role details' check: READ is granted.
  bool get canOpen => grantedScopes.contains(Scope.read);

  /// Siblings in `ordering` order (already so from the server; sorted again,
  /// stably, as the portal does).
  static List<AccessResource> sortByOrdering(Iterable<AccessResource> nodes) {
    final list = nodes.toList();
    final indexed = list.asMap().entries.toList()
      ..sort((a, b) {
        final byOrder = a.value.ordering.compareTo(b.value.ordering);
        return byOrder != 0 ? byOrder : a.key.compareTo(b.key);
      });
    return indexed.map((e) => e.value).toList(growable: false);
  }
}

/// A scope usable on a resource (GET /access/scope/resource/{id}).
@immutable
class AccessScope {
  const AccessScope({
    required this.id,
    required this.code,
    this.description,
    this.resourceOnly = false,
  });

  factory AccessScope.fromJson(JsonMap json) => AccessScope(
    id: _text(json['id']),
    code: _text(json['name']).toUpperCase(),
    description: _optional(json['description']),
    resourceOnly: json['resource'] is Map,
  );

  final String id;

  /// The UPPER_SNAKE name ("VIEW_ACTIVITY_LOGS").
  final String code;

  /// The API's second line ("Read a record"); null shows none (critic 24).
  final String? description;

  /// This resource's own scope (Canvas 8's "Only on {resource}"), not a
  /// global one.
  final bool resourceOnly;
}

/// One scope a subject holds on a resource; [permissionId] revokes it.
@immutable
class ScopeGrant {
  const ScopeGrant({
    required this.permissionId,
    required this.scopeId,
    required this.code,
  });

  factory ScopeGrant.fromJson(JsonMap json) {
    final scope = asJsonMap(json['scope']);
    return ScopeGrant(
      permissionId: _text(json['permissionId']),
      scopeId: _text(scope['id']),
      code: _text(scope['name']).toUpperCase(),
    );
  }

  final String permissionId;
  final String scopeId;
  final String code;
}

/// A role (or a user, on a user-policy resource) holding at least one scope
/// on a resource (GET /access/resource/{id}/permission).
@immutable
class ResourceSubject {
  const ResourceSubject({
    required this.subjectId,
    required this.name,
    this.detail,
    this.policy = AccessPolicy.role,
    this.grants = const [],
  });

  factory ResourceSubject.fromJson(JsonMap json) => ResourceSubject(
    subjectId: _text(json['subjectId']),
    name: _text(json['subjectName']),
    detail: _optional(json['subjectDetail']),
    policy: AccessPolicy.of(null, id: json['policyTypeId']),
    grants: _maps(json['scopes']).map(ScopeGrant.fromJson).toList(),
  );

  final String subjectId;

  /// The role's name or the user's full name.
  final String name;

  /// The role's description or the user's email.
  final String? detail;
  final AccessPolicy policy;
  final List<ScopeGrant> grants;

  /// "{n} permissions".
  int get count => grants.length;

  ScopeGrant? grantFor(String scopeId) {
    for (final grant in grants) {
      if (grant.scopeId == scopeId) return grant;
    }
    return null;
  }

  bool holds(String scopeId) => grantFor(scopeId) != null;
}
