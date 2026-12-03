import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_models.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_requests.dart';

export 'package:umo_bars_portal/features/admin/shared/data/admin_models.dart';
export 'package:umo_bars_portal/features/admin/shared/data/admin_requests.dart'
    show PermissionGrant, RoleInput, kEmployeesPageSize;

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(ref.watch(apiClientProvider)),
);

/// Every Administration call shared by Employees, the employee form, Roles
/// and Permissions; each throws [ApiException] (map it with
/// `adminErrorText`). Reads retry after a connection error only; writes are
/// never retried (creates have nothing the server could dedupe on).
class AdminRepository {
  const AdminRepository(this._api);

  final ApiClient<ApiException> _api;

  // ---- Employees ----

  Future<Paged<Employee>> employees({
    required int page,
    int size = kEmployeesPageSize,
    String? search,
    Period? period,
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => EmployeesRequest(
      page: page,
      size: size,
      search: search,
      period: period,
      cancelToken: cancelToken,
    ),
  );

  Future<List<Employee>> policyUsers({CancelToken? cancelToken}) =>
      _api.runRetrying(() => PolicyUsersRequest(cancelToken: cancelToken));

  Future<EmployeeDetail> employeeDetail(
    String id, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => EmployeeDetailRequest(id, cancelToken: cancelToken),
  );

  /// The new account's id when the answer carries one.
  Future<String?> createEmployee(EmployeeInput input) =>
      _api.run(CreateEmployeeRequest(input));

  /// [email] from [employeeDetail], unchanged.
  Future<void> updateEmployee(
    String id,
    EmployeeInput input, {
    required String email,
  }) => _api.run(UpdateEmployeeRequest(id, input, email: email));

  Future<void> lockEmployee(String id) =>
      _api.run(LockEmployeeAccountRequest(id));

  Future<void> unlockEmployee(String id) =>
      _api.run(UnlockEmployeeAccountRequest(id));

  Future<void> deleteEmployee(String id) => _api.run(DeleteEmployeeRequest(id));

  Future<List<BusinessSummary>> employeeBusinesses(
    String employeeId, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => EmployeeBusinessesRequest(employeeId, cancelToken: cancelToken),
  );

  Future<void> assignBusinesses(String employeeId, List<String> businessIds) =>
      _api.run(AssignBusinessesRequest(employeeId, businessIds));

  // ---- Roles ----

  Future<List<AdminRole>> roles({CancelToken? cancelToken}) =>
      _api.runRetrying(() => AdminRolesRequest(cancelToken: cancelToken));

  Future<List<AdminRole>> allRoles({CancelToken? cancelToken}) =>
      _api.runRetrying(() => AllRolesRequest(cancelToken: cancelToken));

  Future<AdminRole> role(String id, {CancelToken? cancelToken}) =>
      _api.runRetrying(() => RoleRequest(id, cancelToken: cancelToken));

  Future<AdminRole?> createRole(RoleInput input) =>
      _api.run(CreateRoleRequest(input));

  Future<AdminRole?> updateRole(String id, RoleInput input) =>
      _api.run(UpdateRoleRequest(id, input));

  Future<void> deleteRole(String id) => _api.run(DeleteRoleRequest(id));

  Future<List<AccessResource>> roleTree(
    String roleId, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => RolePermissionsRequest(roleId, cancelToken: cancelToken),
  );

  // ---- Permissions ----

  Future<List<AccessResource>> accessResources({CancelToken? cancelToken}) =>
      _api.runRetrying(() => AccessResourcesRequest(cancelToken: cancelToken));

  Future<List<AccessScope>> resourceScopes(
    String resourceId, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => ResourceScopesRequest(resourceId, cancelToken: cancelToken),
  );

  Future<List<ResourceSubject>> resourceSubjects(
    String resourceId, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => ResourcePermissionsRequest(resourceId, cancelToken: cancelToken),
  );

  /// Safe to repeat: the server skips grants that exist.
  Future<void> grant(String resourceId, List<PermissionGrant> grants) =>
      _api.run(GrantPermissionsRequest(resourceId, grants));

  Future<void> revoke(String resourceId, String permissionId) =>
      _api.run(RevokePermissionRequest(resourceId, permissionId));
}
