import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/permissions/permissions_providers.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/features/admin/shared/application/admin_signals.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';
import 'package:umo_bars_portal/features/admin/shared/domain/scope_words.dart';

export 'package:umo_bars_portal/core/api/paged_controller.dart' show PagedState;

/// Roles and permissions are platform-wide, but each answer is the signed-in
/// user's (their filter, their granted scopes): load for the owner on screen,
/// wait while there is none, and load again (keeping the old value) after a
/// sign-in or business switch, so the global screens stay and re-fetch.
Future<T> _forOwner<T>(
  Ref ref,
  Future<T> Function(AdminRepository repo, CancelToken cancel) load,
) {
  final owner = ref.watch(permissionsOwnerProvider);
  if (owner == null) return Completer<T>().future;
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  return load(ref.read(adminRepositoryProvider), cancel);
}

/// Like [_forOwner], for the active business's data (loading while a switch
/// runs).
Future<T> _forBusiness<T>(
  Ref ref,
  Future<T> Function(AdminRepository repo, CancelToken cancel) load,
) {
  final businessId = ref.watch(activeBusinessIdProvider);
  if (businessId == null) return Completer<T>().future;
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  return load(ref.read(adminRepositoryProvider), cancel);
}

// ---- Roles ----

/// GET /administration/user/role, sorted by name: the employee form's chips
/// and the Role permissions list. Invalidated by `afterRoleChange`.
final adminRolesProvider = FutureProvider.autoDispose<List<AdminRole>>(
  (ref) => _forOwner(ref, (repo, cancel) => repo.roles(cancelToken: cancel)),
  retry: noProviderRetry,
);

/// GET /auth/role, every role in server order: the Assign role sheet only
/// (owner, 2/12, answer 2).
final allRolesProvider = FutureProvider.autoDispose<List<AdminRole>>(
  (ref) => _forOwner(ref, (repo, cancel) => repo.allRoles(cancelToken: cancel)),
  retry: noProviderRetry,
);

/// GET /auth/role/{id}: role details opened without a seed.
final roleProvider = FutureProvider.autoDispose.family<AdminRole, String>(
  (ref, id) =>
      _forOwner(ref, (repo, cancel) => repo.role(id, cancelToken: cancel)),
  retry: noProviderRetry,
);

/// GET /access/resource/role/{id}: role details' tree, roots and children
/// in `ordering` order. It does not watch [permissionsChangedProvider]:
/// role details invalidate it when that signal fired and they show again.
final roleTreeProvider = FutureProvider.autoDispose
    .family<List<AccessResource>, String>(
      (ref, roleId) => _forOwner(
        ref,
        (repo, cancel) => repo.roleTree(roleId, cancelToken: cancel),
      ),
      retry: noProviderRetry,
    );

// ---- Permissions ----

/// GET /access/resource: Permissions' menu structure, as the API returns it
/// (portal parity), roots and children in `ordering` order.
final accessResourcesProvider =
    FutureProvider.autoDispose<List<AccessResource>>(
      (ref) => _forOwner(
        ref,
        (repo, cancel) => repo.accessResources(cancelToken: cancel),
      ),
      retry: noProviderRetry,
    );

/// GET /access/scope/resource/{id}, in [scopeOrder] (critic 10).
final resourceScopesProvider = FutureProvider.autoDispose
    .family<List<AccessScope>, String>(
      (ref, resourceId) => _forOwner(
        ref,
        (repo, cancel) async => sortScopes(
          await repo.resourceScopes(resourceId, cancelToken: cancel),
        ),
      ),
      retry: noProviderRetry,
    );

/// GET /access/resource/{id}/permission, A–Z by name: who has a menu and
/// what each holds. A 404 is the orphan case (critic 23): show the error
/// card. `afterPermissionChange(resourceId: …)` reloads it.
final resourceSubjectsProvider = FutureProvider.autoDispose
    .family<List<ResourceSubject>, String>(
      (ref, resourceId) => _forOwner(ref, (repo, cancel) async {
        final subjects = await repo.resourceSubjects(
          resourceId,
          cancelToken: cancel,
        );
        return subjects.toList()..sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      }),
      retry: noProviderRetry,
    );

/// The people a user-policy resource can be assigned to (the viewer's
/// businesses' accounts). Watch it only when such a resource is open.
final policyUsersProvider = FutureProvider.autoDispose<List<Employee>>(
  (ref) => _forBusiness(
    ref,
    (repo, cancel) => repo.policyUsers(cancelToken: cancel),
  ),
  retry: noProviderRetry,
);

// ---- Employees ----

/// GET /auth/user/{id} for Update employee: fresh names, phone, email and
/// role ids, read each time the form opens (nothing else of the answer is
/// kept).
final employeeDetailProvider = FutureProvider.autoDispose
    .family<EmployeeDetail, String>(
      (ref, id) => _forBusiness(
        ref,
        (repo, cancel) => repo.employeeDetail(id, cancelToken: cancel),
      ),
      retry: noProviderRetry,
    );

/// GET /administration/business/user/{id}: the businesses the employee
/// already has (Manage business access's fixed "Has access" rows).
final employeeBusinessesProvider = FutureProvider.autoDispose
    .family<List<BusinessSummary>, String>(
      (ref, employeeId) => _forBusiness(
        ref,
        (repo, cancel) =>
            repo.employeeBusinesses(employeeId, cancelToken: cancel),
      ),
      retry: noProviderRetry,
    );

/// The Employees list's query: the trimmed search and the period (null or
/// open-ended = All time, no dates sent). Both are sent together; the server
/// drops the dates when a search is sent (portal parity).
@immutable
class EmployeesQuery {
  const EmployeesQuery({this.search = '', this.period});

  final String search;
  final Period? period;

  bool get hasSearch => search.isNotEmpty;
  bool get hasPeriod => period != null && !period!.isOpenEnded;

  EmployeesQuery withSearch(String search) =>
      EmployeesQuery(search: search.trim(), period: period);

  EmployeesQuery withPeriod(Period? period) =>
      EmployeesQuery(search: search, period: period);

  @override
  bool operator ==(Object other) =>
      other is EmployeesQuery &&
      other.search == search &&
      other.period == period;

  @override
  int get hashCode => Object.hash(search, period);
}

/// The Employees list: GET /administration/user, 20 a page, newest first,
/// for the active business (a switch shows the skeleton and reloads) and
/// READ on /administration/employees. A search or period change keeps the
/// rows dimmed until its page 1 lands; `afterEmployeeChange` and
/// `afterRoleChange` (rows show role names) read page 1 again. Dropped when
/// Employees closes.
///
/// The period's anchor (the phone's calendar date, critic 4) and its
/// session memory belong to the screen, which passes it with [setPeriod].
final employeesProvider =
    NotifierProvider.autoDispose<
      EmployeesController,
      PagedState<Employee, EmployeesQuery>
    >(EmployeesController.new);

class EmployeesController extends PagedController<Employee, EmployeesQuery> {
  @override
  EmployeesQuery get initialQuery => const EmployeesQuery();

  @override
  Gate? get gate => AdminGates.employees;

  @override
  PagedState<Employee, EmployeesQuery> build() {
    void reload(_, _) => scheduleMicrotask(() {
      if (ref.mounted) unawaited(refresh());
    });
    ref.listen(employeesChangedProvider, reload);
    ref.listen(rolesChangedProvider, reload);
    return super.build();
  }

  @override
  Future<Paged<Employee>> fetch(
    EmployeesQuery query,
    int page,
    CancelToken cancelToken,
  ) => ref
      .read(adminRepositoryProvider)
      .employees(
        page: page,
        search: query.search,
        period: query.period,
        cancelToken: cancelToken,
      );

  @override
  Object? idOf(Employee item) => item.id.isEmpty ? null : item.id;

  void search(String text) => updateQuery((q) => q.withSearch(text));

  void setPeriod(Period? period) => updateQuery((q) => q.withPeriod(period));

  /// "Clear search and period"; the screen puts its own period back on All
  /// time too.
  void clear() => setQuery(const EmployeesQuery());
}
