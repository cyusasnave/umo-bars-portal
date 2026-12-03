import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/passcode/passcode_sheet.dart';
import 'package:umo_bars_portal/features/admin/shared/application/admin_signals.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';
import 'package:umo_bars_portal/features/admin/shared/domain/admin_errors.dart';

/// Which passcode-confirmed change an employee sheet row asked for.
enum EmployeeChange { lock, unlock, delete }

/// How a passcode sheet for an [EmployeeChange] ended.
enum EmployeeChangeResult {
  /// The server made the change.
  done,

  /// 404: the employee was removed elsewhere ("This employee was removed.").
  gone,

  /// 400 "Account is already locked / unlocked": the account already was in
  /// the state asked for; the sheet showed the server's words.
  stale,
}

/// One passcode sheet per change (Canvas 7 EmpLock / EmpDelete; never a
/// shared flag, Specs "One passcode per action"): "Lock {name}’s account?",
/// "Unlock {name}’s account?" or "Delete {name}?" with its consequence
/// line. The passcode is checked, then the call runs in the same sheet
/// under "Locking", "Unlocking" or "Deleting". Wrong passcodes, no
/// connection and refusals stay in the sheet's red line. No "Forgot
/// passcode?", as every M3/M4 passcode confirm (critic 42).
///
/// Resolves to null on Cancel. A 404 closes the sheet at once and resolves
/// to [EmployeeChangeResult.gone]. An "already" 400 keeps the sheet open on
/// the server's words, reloads page 1 behind it, and resolves to
/// [EmployeeChangeResult.stale] once the sheet is closed. A business switch
/// can close the sheet while the call is out; the call then decides the
/// result.
Future<EmployeeChangeResult?> confirmEmployeeChange(
  BuildContext context,
  WidgetRef ref,
  Employee employee,
  EmployeeChange change,
) async {
  final l10n = context.l10n;
  final container = ProviderScope.containerOf(context, listen: false);
  final repository = ref.read(adminRepositoryProvider);
  final name = employee.name;
  final (title, subtitle, busy) = switch (change) {
    EmployeeChange.lock => (
      l10n.empLockTitle(name),
      l10n.empLockBody,
      l10n.empLocking,
    ),
    EmployeeChange.unlock => (
      l10n.empUnlockTitle(name),
      l10n.empUnlockBody,
      l10n.empUnlocking,
    ),
    EmployeeChange.delete => (
      l10n.deleteNameTitle(name),
      l10n.empDeleteBody,
      l10n.deleting,
    ),
  };

  Future<void> run() => switch (change) {
    EmployeeChange.lock => repository.lockEmployee(employee.id),
    EmployeeChange.unlock => repository.unlockEmployee(employee.id),
    EmployeeChange.delete => repository.deleteEmployee(employee.id),
  };

  EmployeeChangeResult? refused;
  Future<PasscodeCheck<bool>>? pending;
  final done = await showPasscodeSheet<bool>(
    context,
    title: title,
    subtitle: subtitle,
    onSubmit: (passcode) => pending = verifyPasscodeThen<bool>(
      ref,
      passcode,
      busyLabel: busy,
      () async {
        try {
          await run();
          return const PasscodeCheck.accepted(true);
        } catch (error) {
          if (isOfflineError(error)) {
            return PasscodeCheck.offline(
              change == EmployeeChange.delete
                  ? l10n.empDeleteOffline
                  : l10n.empChangeOffline,
            );
          }
          if (isEmployeeGone(error)) {
            // The flow closes the employee sheet, drops the row and says so.
            refused = EmployeeChangeResult.gone;
            return const PasscodeCheck.handOff(false);
          }
          if (change != EmployeeChange.delete &&
              error is BadRequestException &&
              (error.message ?? '').toLowerCase().contains('already')) {
            refused = EmployeeChangeResult.stale;
            container.afterEmployeeChange();
          }
          final text = adminErrorText(l10n, error, fallback: '');
          return PasscodeCheck.failed(text.isEmpty ? null : text);
        }
      },
    ),
  );
  if (done == true) return EmployeeChangeResult.done;
  if (pending case final check?) {
    try {
      if (await check is PasscodeAccepted<bool>) {
        return EmployeeChangeResult.done;
      }
    } catch (_) {
      // The sheet reports a failed check itself; nothing was changed.
    }
  }
  return refused;
}
