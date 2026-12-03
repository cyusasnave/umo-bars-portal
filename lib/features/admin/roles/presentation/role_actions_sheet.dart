import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/admin/roles/presentation/delete_role.dart';
import 'package:umo_bars_portal/features/admin/roles/presentation/role_form_sheet.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';

/// The rows the role ⋯ sheet may show (hidden while the scopes load): Edit
/// role (UPDATE employees), Change permissions (READ permissions), Delete
/// role (DELETE employees). Built-in roles get them like any other (owner,
/// 2/12, answer 3).
typedef RoleActionGates = ({bool edit, bool permissions, bool delete});

RoleActionGates watchRoleActionGates(WidgetRef ref) => (
  edit: ref.watch(allowsProvider(AdminGates.roleUpdate)) == true,
  permissions: ref.watch(allowsProvider(AdminGates.permissions)) == true,
  delete: ref.watch(allowsProvider(AdminGates.roleDelete)) == true,
);

extension RoleActionGatesX on RoleActionGates {
  /// The ⋯ button shows only when one of its rows would.
  bool get any => edit || permissions || delete;
}

/// What the role ⋯ flow asks the details screen to do.
sealed class RoleActionResult {
  const RoleActionResult();
}

/// Saved from Update role: show [role]'s name and description.
final class RoleEdited extends RoleActionResult {
  const RoleEdited(this.role);

  final AdminRole role;
}

/// Push Permissions, with the role's name as the back label.
final class RoleChangePermissions extends RoleActionResult {
  const RoleChangePermissions();
}

/// Deleted ([gone] false) or already gone: leave the details.
final class RoleRemoved extends RoleActionResult {
  const RoleRemoved({required this.gone});

  final bool gone;
}

enum _Step { actions, edit, passcode }

enum _Pick { edit, permissions, delete }

/// More actions (Canvas 7): the grey sheet titled with the role's name, a
/// card of Edit role and Change permissions, then Delete role. Edit role
/// replaces it with the Update role sheet, which closes back to the details;
/// Delete role with the passcode sheet, whose Cancel brings the actions
/// back. A business switch ends the flow.
Future<RoleActionResult?> runRoleActions(
  BuildContext context,
  WidgetRef ref,
  AdminRole role,
  RoleActionGates gates,
) {
  final businessId = ref.read(activeBusinessIdProvider);
  return runSheetFlow<_Step, RoleActionResult>(
    context,
    initial: _Step.actions,
    step: (step) async {
      // Checked before each step, so a delete that landed still closes the
      // details, but the actions never reopen under another business's gates.
      if (!context.mounted ||
          ref.read(activeBusinessIdProvider) != businessId) {
        return const SheetStep.done();
      }
      switch (step) {
        case _Step.actions:
          final picked = await showWhileSameBusiness(
            context,
            () => _showActionsSheet(context, role, gates),
          );
          return switch (picked) {
            null => const SheetStep.done(),
            _Pick.edit => const SheetStep.next(_Step.edit),
            _Pick.permissions => const SheetStep.done(RoleChangePermissions()),
            _Pick.delete => const SheetStep.next(_Step.passcode),
          };
        case _Step.edit:
          final saved = await showRoleFormSheet(context, role: role);
          return SheetStep.done(saved == null ? null : RoleEdited(saved));
        case _Step.passcode:
          final result = await confirmDeleteRole(context, ref, role);
          return switch (result) {
            null => const SheetStep.next(_Step.actions),
            RoleDeleteResult.deleted => const SheetStep.done(
              RoleRemoved(gone: false),
            ),
            RoleDeleteResult.gone => const SheetStep.done(
              RoleRemoved(gone: true),
            ),
          };
      }
    },
  );
}

Future<_Pick?> _showActionsSheet(
  BuildContext context,
  AdminRole role,
  RoleActionGates gates,
) {
  return showUmoSheet<_Pick>(
    context,
    title: role.name,
    grey: true,
    padding: EdgeInsets.zero,
    child: Builder(
      builder: (context) {
        final l10n = context.l10n;
        void pick(_Pick value) => Navigator.of(context).pop(value);
        final rows = [
          if (gates.edit)
            UmoListRow(
              title: l10n.roleEdit,
              leading: const RowIcon.plain(Symbols.edit_rounded),
              chevron: true,
              minHeight: 60,
              padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
              onTap: () => pick(_Pick.edit),
            ),
          if (gates.permissions)
            UmoListRow(
              title: l10n.roleChangePermissions,
              leading: const RowIcon.plain(
                Symbols.admin_panel_settings_rounded,
              ),
              chevron: true,
              minHeight: 60,
              padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
              onTap: () => pick(_Pick.permissions),
            ),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (rows.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: UmoGroupedCard(children: rows),
              ),
            if (gates.delete)
              Padding(
                padding: EdgeInsets.fromLTRB(16, rows.isEmpty ? 0 : 8, 16, 0),
                child: UmoDestructiveLink(
                  label: l10n.roleDelete,
                  icon: Symbols.delete_rounded,
                  onPressed: () => pick(_Pick.delete),
                ),
              ),
          ],
        );
      },
    ),
  );
}
