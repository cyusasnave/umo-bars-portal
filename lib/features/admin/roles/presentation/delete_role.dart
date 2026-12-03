import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/passcode/passcode_sheet.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/features/admin/shared/application/admin_signals.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';
import 'package:umo_bars_portal/features/admin/shared/domain/admin_errors.dart';

enum RoleDeleteResult {
  deleted,

  /// The server no longer has the role (404, deleted elsewhere).
  gone,
}

/// "Delete the {name} role?" on the passcode keypad (Canvas 7): the passcode
/// is checked, then DELETE /auth/role/{id} runs in the same sheet under
/// "Deleting". A wrong passcode, no connection, a role still given to
/// employees (fk_role_user_role → roleInUse) or another refusal stays in the
/// sheet's error line; nothing is deleted then. Resolves to
/// [RoleDeleteResult.deleted] or [RoleDeleteResult.gone] (both reload the
/// role lists), or null on Cancel or a business switch that left the role.
Future<RoleDeleteResult?> confirmDeleteRole(
  BuildContext context,
  WidgetRef ref,
  AdminRole role,
) async {
  final l10n = context.l10n;
  final container = ProviderScope.containerOf(context, listen: false);
  final repository = container.read(adminRepositoryProvider);
  Future<PasscodeCheck<RoleDeleteResult>>? pending;
  final result = await showWhileSameBusiness<RoleDeleteResult>(
    context,
    () => showPasscodeSheet<RoleDeleteResult>(
      context,
      title: l10n.roleDeleteTitle(role.name),
      subtitle: l10n.roleDeleteBody,
      onSubmit: (passcode) => pending = verifyPasscodeThen<RoleDeleteResult>(
        ref,
        passcode,
        busyLabel: l10n.deleting,
        () async {
          try {
            await repository.deleteRole(role.id);
            container.afterRoleChange();
            return const PasscodeCheck.accepted(RoleDeleteResult.deleted);
          } catch (error) {
            if (isOfflineError(error)) {
              return PasscodeCheck.offline(l10n.roleDeleteOffline);
            }
            if (isAdminGone(error)) {
              container.afterRoleChange();
              return const PasscodeCheck.handOff(RoleDeleteResult.gone);
            }
            final known = adminServerError(error);
            return PasscodeCheck.failed(
              known == null ? null : adminServerErrorText(l10n, known),
            );
          }
        },
      ),
    ),
  );
  if (result != null) return result;
  // A business switch can close the sheet while the DELETE is running; a
  // delete that landed still counts.
  if (pending case final check?) {
    try {
      switch (await check) {
        case PasscodeAccepted(:final value):
          return value;
        case PasscodeHandOff(:final value):
          return value;
        default:
          break;
      }
    } catch (_) {}
  }
  return null;
}
