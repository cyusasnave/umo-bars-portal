import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/admin/employees/presentation/business_access_sheet.dart';
import 'package:umo_bars_portal/features/admin/employees/presentation/employee_actions.dart';
import 'package:umo_bars_portal/features/admin/employees/presentation/employee_rows.dart';
import 'package:umo_bars_portal/features/admin/shared/application/admin_signals.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';

/// What the employee sheet closed with; null when it was dismissed.
enum EmployeeSheetAction { edit, manageAccess, lock, unlock, delete }

/// An employee whose row should leave the list: deleted here, or found
/// gone (404).
typedef EmployeeRemoved = ({Employee employee, bool deleted});

sealed class _Step {
  const _Step(this.employee);
  final Employee employee;
}

final class _Details extends _Step {
  const _Details(super.employee);
}

final class _Edit extends _Step {
  const _Edit(super.employee);
}

final class _Manage extends _Step {
  const _Manage(super.employee);
}

final class _Change extends _Step {
  const _Change(super.employee, this.change);
  final EmployeeChange change;
}

/// The employee sheet and what it leads to, one sheet at a time
/// (`runSheetFlow`, never a sheet on a sheet):
/// - Edit: the sheet closes and Update employee opens with the row as its
///   seed; the sheet doesn't come back after the form.
/// - Manage business access: its Close or a save brings this sheet back.
/// - Lock / Unlock account: Cancel brings this sheet back; success brings
///   it back with the new state, [onLockChanged] lets the row show it at
///   once and the toast says so; an "already" refusal does the same
///   without the toast.
/// - Delete employee: Cancel brings this sheet back; success ends the flow.
///
/// A business switch closes whatever is open. Resolves to the employee
/// whose row should leave (deleted, or a 404 on lock, unlock or delete);
/// the list reloads once the row has left.
Future<EmployeeRemoved?> runEmployeeFlow(
  BuildContext context,
  WidgetRef ref,
  Employee employee, {
  required ValueChanged<Employee> onLockChanged,
}) {
  final container = ProviderScope.containerOf(context, listen: false);
  final businessId = ref.read(activeBusinessIdProvider);
  final l10n = context.l10n;

  return runSheetFlow<_Step, EmployeeRemoved>(
    context,
    initial: _Details(employee),
    step: (step) async {
      if (!context.mounted ||
          ref.read(activeBusinessIdProvider) != businessId) {
        return const SheetStep.done();
      }
      final employee = step.employee;
      switch (step) {
        case _Details():
          final action = await showWhileSameBusiness(
            context,
            () => showEmployeeSheet(context, employee),
          );
          return switch (action) {
            EmployeeSheetAction.edit => SheetStep.next(_Edit(employee)),
            EmployeeSheetAction.manageAccess => SheetStep.next(
              _Manage(employee),
            ),
            EmployeeSheetAction.lock => SheetStep.next(
              _Change(employee, EmployeeChange.lock),
            ),
            EmployeeSheetAction.unlock => SheetStep.next(
              _Change(employee, EmployeeChange.unlock),
            ),
            EmployeeSheetAction.delete => SheetStep.next(
              _Change(employee, EmployeeChange.delete),
            ),
            null => const SheetStep.done(),
          };
        case _Edit():
          unawaited(
            context.push(
              Routes.adminEmployeeEdit(employee.id),
              extra: employee,
            ),
          );
          return const SheetStep.done();
        case _Manage():
          // The access sheet guards the business switch and shows its toast.
          final saved = await showBusinessAccessSheet(
            context,
            ref,
            employeeId: employee.id,
            employeeName: employee.name,
          );
          if (saved == true) container.afterEmployeeChange();
          return SheetStep.next(_Details(employee));
        case _Change(:final change):
          final result = await showWhileSameBusiness(
            context,
            () => confirmEmployeeChange(context, ref, employee, change),
          );
          if (change == EmployeeChange.delete) {
            return switch (result) {
              EmployeeChangeResult.done => SheetStep.done((
                employee: employee,
                deleted: true,
              )),
              EmployeeChangeResult.gone => SheetStep.done((
                employee: employee,
                deleted: false,
              )),
              _ => SheetStep.next(_Details(employee)),
            };
          }
          switch (result) {
            case null:
              return SheetStep.next(_Details(employee));
            case EmployeeChangeResult.gone:
              return SheetStep.done((employee: employee, deleted: false));
            case EmployeeChangeResult.done || EmployeeChangeResult.stale:
              final updated = employee.copyWith(
                locked: change == EmployeeChange.lock,
              );
              onLockChanged(updated);
              // A stale result already reloaded behind the passcode sheet.
              if (result == EmployeeChangeResult.done) {
                container.afterEmployeeChange();
              }
              if (result == EmployeeChangeResult.done && context.mounted) {
                showUmoToast(
                  context,
                  change == EmployeeChange.lock
                      ? l10n.empLockedToast
                      : l10n.empUnlockedToast,
                );
              }
              return SheetStep.next(_Details(updated));
          }
      }
    },
  );
}

/// The grey employee sheet (Canvas 7 EmpDetail): the full name as its
/// title (wrapping), First name, Last name, Phone number, Role(s) and
/// Status, then the actions card and "Delete employee". Read-only: the data
/// comes from the list row.
Future<EmployeeSheetAction?> showEmployeeSheet(
  BuildContext context,
  Employee employee,
) => showUmoSheet<EmployeeSheetAction>(
  context,
  title: employee.name,
  grey: true,
  child: EmployeeDetails(employee: employee),
);

/// The sheet's body. Each action shows only with its scope on
/// /administration/employees (hidden, never dimmed; closed while scopes
/// load):
/// - Edit: UPDATE.
/// - Manage business access: UPDATE, and the viewer (not the employee) is
///   neither a super administrator nor support staff and has several
///   businesses, as on the portal (critic 54).
/// - Lock / Unlock account: LOCK_AND_UNLOCK_ACCOUNTS.
/// - Delete employee: DELETE.
///
/// Lock and Delete never show on the viewer's own row (owner, 2/12,
/// answer 6); Edit stays.
class EmployeeDetails extends ConsumerWidget {
  const EmployeeDetails({super.key, required this.employee});

  final Employee employee;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final viewerId = ref.watch(
      sessionControllerProvider.select((s) => s.user?.id),
    );
    final config = ref.watch(sessionControllerProvider.select((s) => s.config));
    final self = viewerId != null && viewerId == employee.id;
    final canUpdate =
        ref.watch(allowsProvider(AdminGates.employeeUpdate)) == true;
    final canManage =
        canUpdate &&
        config != null &&
        !config.superAdministrator &&
        !config.supportStaff &&
        config.assignedToMultipleBusinesses;
    final canLock =
        !self && ref.watch(allowsProvider(AdminGates.employeeLock)) == true;
    final canDelete =
        !self && ref.watch(allowsProvider(AdminGates.employeeDelete)) == true;

    void pick(EmployeeSheetAction action) => Navigator.of(context).pop(action);

    Widget actionRow({
      required IconData icon,
      required String label,
      required String semanticLabel,
      required EmployeeSheetAction action,
    }) => UmoListRow(
      title: label,
      leading: RowIcon.plain(icon),
      chevron: true,
      minHeight: 60,
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
      semanticLabel: semanticLabel,
      onTap: () => pick(action),
    );

    final name = employee.name;
    final locked = employee.locked;
    final actions = [
      if (canUpdate)
        actionRow(
          icon: Symbols.edit_rounded,
          label: l10n.empEdit,
          semanticLabel: l10n.empEditA11y(name),
          action: EmployeeSheetAction.edit,
        ),
      if (canManage)
        actionRow(
          icon: Symbols.domain_rounded,
          label: l10n.empManageAccess,
          semanticLabel: l10n.empManageAccess,
          action: EmployeeSheetAction.manageAccess,
        ),
      if (canLock)
        actionRow(
          icon: locked ? Symbols.lock_open_rounded : Symbols.lock_rounded,
          label: locked ? l10n.empUnlockAccount : l10n.empLockAccount,
          semanticLabel: locked
              ? l10n.empUnlockA11y(name)
              : l10n.empLockA11y(name),
          action: locked
              ? EmployeeSheetAction.unlock
              : EmployeeSheetAction.lock,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DetailCard(
          children: [
            KeyValueRow(label: l10n.empFirstName, value: employee.firstName),
            KeyValueRow(label: l10n.empLastName, value: employee.lastName),
            KeyValueRow(
              label: l10n.empPhone,
              value: employeePhoneText(employee),
            ),
            KeyValueRow(
              label: employee.roles.length > 1 ? l10n.empRoles : l10n.empRole,
              value: employeeRolesText(l10n, employee),
            ),
            KeyValueRow(
              label: l10n.empStatus,
              value: employeeStatusText(l10n, employee),
            ),
          ],
        ),
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 12),
          UmoGroupedCard(children: actions),
        ],
        // Canvas 7: the body ends 8 pt under its last card, then the link's
        // own block (0 16 34 16).
        if (canDelete)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: SizedBox(
              width: double.infinity,
              child: UmoDestructiveLink(
                icon: Symbols.delete_rounded,
                label: l10n.empDelete,
                onPressed: () => pick(EmployeeSheetAction.delete),
              ),
            ),
          ),
      ],
    );
  }
}
