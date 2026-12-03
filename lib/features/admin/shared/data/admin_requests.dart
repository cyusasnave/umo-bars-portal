import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_models.dart';

String _seg(String id) => Uri.encodeComponent(id);

const _users = '/administration/user';
const _authUser = '/auth/user';
const _authRole = '/auth/role';
const _resource = '/access/resource';

/// The employees list's page size (critic 6).
const kEmployeesPageSize = 20;

/// GET /administration/user: the viewer's businesses' accounts, newest
/// first. The dates go only with a bounded [period], both or neither; the
/// server drops them whenever [search] is sent, and its search is
/// case-sensitive (portal parity, reported).
class EmployeesRequest extends ApiRequest<Paged<Employee>> {
  EmployeesRequest({
    required int page,
    int size = kEmployeesPageSize,
    String? search,
    Period? period,
    super.cancelToken,
  }) : super(
         path: _users,
         method: HttpMethod.get,
         queryParameters: ListParams(
           page: page < 1 ? 1 : page,
           size: size < 1 ? 1 : size,
           search: search,
           startDate: period == null || period.isOpenEnded ? null : period.from,
           endDate: period == null || period.isOpenEnded ? null : period.to,
         ).toQuery(),
         decoder: (body) => Paged.fromJson(body, Employee.fromJson),
       );
}

/// The people a user-policy resource can be given to: every account of the
/// viewer's businesses in one page, as the portal asks.
class PolicyUsersRequest extends ApiRequest<List<Employee>> {
  PolicyUsersRequest({super.cancelToken})
    : super(
        path: _users,
        method: HttpMethod.get,
        queryParameters: const {'page': 1, 'size': 1000000},
        decoder: (body) => decodeList(body, Employee.fromJson),
      );
}

/// GET /auth/user/{id}. The decoder keeps only [EmployeeDetail]'s fields;
/// the raw body (with the two-factor secret) is dropped at once.
class EmployeeDetailRequest extends ApiRequest<EmployeeDetail> {
  EmployeeDetailRequest(String id, {super.cancelToken})
    : super(
        path: '$_authUser/${_seg(id)}',
        method: HttpMethod.get,
        decoder: (body) => decodeObject(body, EmployeeDetail.fromJson),
      );
}

/// POST /administration/user: the account, assigned to the viewer's active
/// business. Only the id in the answer is real. Never retried.
class CreateEmployeeRequest extends ApiRequest<String?> {
  CreateEmployeeRequest(EmployeeInput input)
    : super(
        path: _users,
        method: HttpMethod.post,
        body: input.toCreateJson(),
        decoder: (body) {
          final id = asJsonMap(envelopeData(body))['id'];
          return id == null || '$id'.isEmpty ? null : '$id';
        },
      );
}

/// PATCH /auth/user/update-basic-information/{id} with the current [email].
class UpdateEmployeeRequest extends ApiRequest<String?> {
  UpdateEmployeeRequest(String id, EmployeeInput input, {required String email})
    : super(
        path: '$_authUser/update-basic-information/${_seg(id)}',
        method: HttpMethod.patch,
        body: input.toUpdateJson(email),
        decoder: decodeAck,
      );
}

/// DELETE /auth/user/lock-account/{id}. 400 "Account is already locked" on
/// a stale row.
class LockEmployeeAccountRequest extends ApiRequest<String?> {
  LockEmployeeAccountRequest(String id)
    : super(
        path: '$_authUser/lock-account/${_seg(id)}',
        method: HttpMethod.delete,
        decoder: decodeAck,
      );
}

/// PATCH /auth/user/unlock-account/{id} with `{}`, as the portal sends.
class UnlockEmployeeAccountRequest extends ApiRequest<String?> {
  UnlockEmployeeAccountRequest(String id)
    : super(
        path: '$_authUser/unlock-account/${_seg(id)}',
        method: HttpMethod.patch,
        body: const <String, Object?>{},
        decoder: decodeAck,
      );
}

/// DELETE /auth/user/{id}: a soft delete; the phone can be reused.
class DeleteEmployeeRequest extends ApiRequest<String?> {
  DeleteEmployeeRequest(String id)
    : super(
        path: '$_authUser/${_seg(id)}',
        method: HttpMethod.delete,
        decoder: decodeAck,
      );
}

/// GET /administration/business/user/{id}: the employee's businesses, maybe
/// some the viewer doesn't have (intersect with the viewer's list).
class EmployeeBusinessesRequest extends ApiRequest<List<BusinessSummary>> {
  EmployeeBusinessesRequest(String employeeId, {super.cancelToken})
    : super(
        path: '/administration/business/user/${_seg(employeeId)}',
        method: HttpMethod.get,
        decoder: (body) => decodeList(body, BusinessSummary.fromJson),
      );
}

/// POST /administration/business/user/{id}: adds access only; send only the
/// newly picked ids (at least one).
class AssignBusinessesRequest extends ApiRequest<String?> {
  AssignBusinessesRequest(String employeeId, List<String> businessIds)
    : super(
        path: '/administration/business/user/${_seg(employeeId)}',
        method: HttpMethod.post,
        body: {'businessIds': businessIds},
        decoder: decodeAck,
      );
}

/// GET /administration/user/role: sorted by name, without the roles the
/// server hides from non super administrators.
class AdminRolesRequest extends ApiRequest<List<AdminRole>> {
  AdminRolesRequest({super.cancelToken})
    : super(
        path: '$_users/role',
        method: HttpMethod.get,
        decoder: (body) => decodeList(body, AdminRole.fromJson),
      );
}

/// GET /auth/role: every role in server order, hidden ones included. The
/// Assign role sheet's list (owner, 2/12, answer 2).
class AllRolesRequest extends ApiRequest<List<AdminRole>> {
  AllRolesRequest({super.cancelToken})
    : super(
        path: _authRole,
        method: HttpMethod.get,
        decoder: (body) => decodeList(body, AdminRole.fromJson),
      );
}

/// GET /auth/role/{id}: role details opened without its row.
class RoleRequest extends ApiRequest<AdminRole> {
  RoleRequest(String id, {super.cancelToken})
    : super(
        path: '$_authRole/${_seg(id)}',
        method: HttpMethod.get,
        decoder: (body) => decodeObject(body, AdminRole.fromJson),
      );
}

/// The role sheet's body. PUT replaces both fields, so both are always sent.
@immutable
class RoleInput {
  const RoleInput({required this.name, required this.description});

  final String name;
  final String description;

  JsonMap toJson() => {'name': name, 'description': description};
}

AdminRole? _savedRole(Object? body) {
  final role = decodeObject(body, AdminRole.fromJson);
  return role.id.isEmpty ? null : role;
}

/// POST /auth/role. Not deduped by the server: never retried.
class CreateRoleRequest extends ApiRequest<AdminRole?> {
  CreateRoleRequest(RoleInput input)
    : super(
        path: _authRole,
        method: HttpMethod.post,
        body: input.toJson(),
        decoder: _savedRole,
      );
}

/// PUT /auth/role/{id}.
class UpdateRoleRequest extends ApiRequest<AdminRole?> {
  UpdateRoleRequest(String id, RoleInput input)
    : super(
        path: '$_authRole/${_seg(id)}',
        method: HttpMethod.put,
        body: input.toJson(),
        decoder: _savedRole,
      );
}

/// DELETE /auth/role/{id}: refused with a 500 (fk_role_user_role) while any
/// account holds the role.
class DeleteRoleRequest extends ApiRequest<String?> {
  DeleteRoleRequest(String id)
    : super(
        path: '$_authRole/${_seg(id)}',
        method: HttpMethod.delete,
        decoder: decodeAck,
      );
}

/// GET /access/resource/role/{id}: the role's tree (role-policy resources
/// only), each node with the scopes the role holds.
class RolePermissionsRequest extends ApiRequest<List<AccessResource>> {
  RolePermissionsRequest(String roleId, {super.cancelToken})
    : super(
        path: '$_resource/role/${_seg(roleId)}',
        method: HttpMethod.get,
        decoder: (body) => AccessResource.sortByOrdering(
          decodeList(body, AccessResource.fromJson),
        ),
      );
}

/// GET /access/resource with no page or size: the whole catalog, every
/// root.
class AccessResourcesRequest extends ApiRequest<List<AccessResource>> {
  AccessResourcesRequest({super.cancelToken})
    : super(
        path: _resource,
        method: HttpMethod.get,
        decoder: (body) => AccessResource.sortByOrdering(
          decodeList(body, AccessResource.fromJson),
        ),
      );
}

/// GET /access/scope/resource/{id}: global scopes plus the resource's own,
/// in no defined order (sort with `sortScopes`).
class ResourceScopesRequest extends ApiRequest<List<AccessScope>> {
  ResourceScopesRequest(String resourceId, {super.cancelToken})
    : super(
        path: '/access/scope/resource/${_seg(resourceId)}',
        method: HttpMethod.get,
        decoder: (body) => decodeList(body, AccessScope.fromJson),
      );
}

/// GET /access/resource/{id}/permission: who holds what. A 404 also means a
/// granted role or user was deleted (critic 23).
class ResourcePermissionsRequest extends ApiRequest<List<ResourceSubject>> {
  ResourcePermissionsRequest(String resourceId, {super.cancelToken})
    : super(
        path: '$_resource/${_seg(resourceId)}/permission',
        method: HttpMethod.get,
        decoder: (body) => decodeList(body, ResourceSubject.fromJson),
      );
}

/// One grant: a role (or user) id and a scope id.
typedef PermissionGrant = ({String subjectId, String scopeId});

/// POST /access/resource/{id}/permission with a bare JSON array. Existing
/// grants are skipped, so a repeat is harmless.
class GrantPermissionsRequest extends ApiRequest<String?> {
  GrantPermissionsRequest(String resourceId, List<PermissionGrant> grants)
    : super(
        path: '$_resource/${_seg(resourceId)}/permission',
        method: HttpMethod.post,
        body: [
          for (final g in grants)
            {'subjectId': g.subjectId, 'scopeId': g.scopeId},
        ],
        decoder: decodeAck,
      );
}

/// DELETE /access/resource/{id}/permission/{permissionId}.
class RevokePermissionRequest extends ApiRequest<String?> {
  RevokePermissionRequest(String resourceId, String permissionId)
    : super(
        path: '$_resource/${_seg(resourceId)}/permission/${_seg(permissionId)}',
        method: HttpMethod.delete,
        decoder: decodeAck,
      );
}
