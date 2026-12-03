import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart' as lookups;
import 'package:umo_bars_portal/core/permissions/permissions_providers.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/features/admin/shared/application/admin_providers.dart';

/// What an Administration write changed. Forms and sheets bump a topic;
/// screens watch or listen to theirs, so no admin feature imports
/// another's providers.
enum AdminTopic { employees, roles, permissions }

/// A counter per topic that only goes up.
///
/// ```dart
/// ref.listen(adminChangedProvider(AdminTopic.permissions), (_, _) => …);
/// ```
final adminChangedProvider =
    NotifierProvider.family<AdminChangedNotifier, int, AdminTopic>(
      AdminChangedNotifier.new,
    );

class AdminChangedNotifier extends Notifier<int> {
  AdminChangedNotifier(this.topic);

  final AdminTopic topic;

  @override
  int build() => 0;

  void bump() => state++;
}

/// The three signals by name.
final employeesChangedProvider = adminChangedProvider(AdminTopic.employees);
final rolesChangedProvider = adminChangedProvider(AdminTopic.roles);
final permissionsChangedProvider = adminChangedProvider(AdminTopic.permissions);

/// The operations the helpers need, so they work from a [Ref], a
/// [WidgetRef] or a [ProviderContainer] (a save that lands after its sheet
/// closed still reaches the lists).
class _Ops {
  const _Ops(this.read, this.invalidate);

  final T Function<T>(ProviderListenable<T> provider) read;
  final void Function(ProviderOrFamily provider) invalidate;

  void bump(AdminTopic topic) =>
      read(adminChangedProvider(topic).notifier).bump();

  /// After an employee is created, edited, locked, unlocked or deleted:
  /// Employees reads page 1 again, and Orders' Server filter and the
  /// employee lookup (Reports' charge form) are reloaded.
  void employeeChanged() {
    invalidate(lookups.sellersProvider);
    invalidate(lookups.employeesProvider);
    bump(AdminTopic.employees);
  }

  /// After a role is created, renamed or deleted: the role list, the form's
  /// chips and the Assign sheet's list reload, and Employees underneath
  /// reads page 1 again (its rows show role names).
  void roleChanged() {
    invalidate(adminRolesProvider);
    invalidate(allRolesProvider);
    bump(AdminTopic.roles);
  }

  /// After a grant or revoke: the viewer's own menu and every route's
  /// scopes reload (they may hold the edited role), [resourceId]'s holders
  /// reload, and role details lower in the stack hear
  /// [permissionsChangedProvider].
  void permissionChanged(String? resourceId) {
    final owner = read(permissionsOwnerProvider);
    if (owner != null) invalidate(menuTreeProvider(owner));
    invalidate(routeScopesProvider);
    if (resourceId != null) invalidate(resourceSubjectsProvider(resourceId));
    bump(AdminTopic.permissions);
  }

  /// After the viewer edited their own account: the session configuration
  /// (name, roles), the menu and the scopes.
  void selfEdited() {
    // A failed read is retried by pull to refresh or the next resume.
    unawaited(
      read(sessionControllerProvider.notifier)
          .recheckConfig()
          .then<void>((_) {}, onError: (_) {}),
    );
    permissionChanged(null);
  }
}

extension AdminChangedRefX on Ref {
  _Ops get _ops => _Ops(<T>(ProviderListenable<T> p) => read(p), invalidate);

  void afterEmployeeChange() => _ops.employeeChanged();
  void afterRoleChange() => _ops.roleChanged();
  void afterPermissionChange({String? resourceId}) =>
      _ops.permissionChanged(resourceId);
  void afterSelfEdit() => _ops.selfEdited();
}

extension AdminChangedWidgetRefX on WidgetRef {
  _Ops get _ops => _Ops(<T>(ProviderListenable<T> p) => read(p), invalidate);

  void afterEmployeeChange() => _ops.employeeChanged();
  void afterRoleChange() => _ops.roleChanged();
  void afterPermissionChange({String? resourceId}) =>
      _ops.permissionChanged(resourceId);
  void afterSelfEdit() => _ops.selfEdited();
}

extension AdminChangedContainerX on ProviderContainer {
  _Ops get _ops => _Ops(<T>(ProviderListenable<T> p) => read(p), invalidate);

  void afterEmployeeChange() => _ops.employeeChanged();
  void afterRoleChange() => _ops.roleChanged();
  void afterPermissionChange({String? resourceId}) =>
      _ops.permissionChanged(resourceId);
  void afterSelfEdit() => _ops.selfEdited();
}
