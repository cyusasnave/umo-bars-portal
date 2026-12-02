import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/widgets/passcode/passcode_sheet.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/inventory/movements/data/movement_models.dart';
import 'package:umo_bars_portal/features/inventory/movements/data/movement_requests.dart';
import 'package:umo_bars_portal/features/inventory/movements/presentation/movement_details_sheet.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/movement_kind.dart';

/// How the passcode delete ended.
sealed class MovementDeleteResult {
  const MovementDeleteResult();
}

final class MovementDeleted extends MovementDeleteResult {
  const MovementDeleted();
}

/// The server refused it ("Insufficient stock for product 'Fanta Orange 30
/// cl'. Current stock: 0, Requested: 1"); [gone] when it no longer exists.
final class MovementDeleteRefused extends MovementDeleteResult {
  const MovementDeleteRefused(this.message, {this.gone = false});

  final String message;
  final bool gone;
}

/// "Delete this adjustment?" / "Delete this entry?" on the passcode keypad:
/// the passcode is checked, then DELETE /core/stock-adjustment/{id} runs in
/// the same sheet under "Deleting". A wrong passcode, no connection or an
/// unreadable failure stay in the sheet's line; a server refusal closes the
/// sheet with its message (the details sheet comes back with it as a toast).
/// Null on Cancel.
Future<MovementDeleteResult?> confirmDeleteMovement(
  BuildContext context,
  WidgetRef ref, {
  required MovementKind kind,
  required StockMovement movement,
}) async {
  final l10n = context.l10n;
  final repository = ref.read(movementRepositoryProvider);
  Future<PasscodeCheck<MovementDeleteResult>>? pending;
  final result = await showPasscodeSheet<MovementDeleteResult>(
    context,
    title: kind.deleteTitle(l10n),
    subtitle: l10n.movDeleteBody,
    onSubmit: (passcode) => pending = verifyPasscodeThen<MovementDeleteResult>(
      ref,
      passcode,
      busyLabel: l10n.deleting,
      () async {
        try {
          await repository.delete(movement.id);
          return const PasscodeCheck.accepted(MovementDeleted());
        } catch (error) {
          if (isOfflineError(error)) return const PasscodeCheck.offline();
          final message = switch (error) {
            BadRequestException(:final message) ||
            ConflictException(:final message) ||
            ForbiddenException(:final message) ||
            NotFoundException(:final message) => message?.trim(),
            _ => null,
          };
          if (message == null || message.isEmpty) {
            return const PasscodeCheck.failed();
          }
          return PasscodeCheck.handOff(
            MovementDeleteRefused(message, gone: error is NotFoundException),
          );
        }
      },
    ),
  );
  if (result != null) return result;
  // A business switch closed the sheet while the delete was out: the
  // server's answer still decides.
  if (pending case final check?) {
    try {
      if (await check case PasscodeAccepted(:final value)) return value;
    } catch (_) {
      // The sheet reported the failure; nothing was deleted.
    }
  }
  return null;
}

sealed class _Step {
  const _Step();
}

final class _Details extends _Step {
  const _Details();
}

final class _Delete extends _Step {
  const _Delete();
}

/// How the flow left the list: the entry was deleted ([deleted]) or found
/// gone, and its row should leave.
typedef MovementRemoved = ({StockMovement movement, bool deleted});

/// Details sheet → passcode delete, one sheet at a time. Cancel on the
/// passcode brings the details back; a refusal brings them back with the
/// server's message as an error toast; an entry deleted elsewhere closes
/// the flow with that message. A business switch closes whatever is open.
Future<MovementRemoved?> runMovementFlow(
  BuildContext context,
  WidgetRef ref, {
  required MovementKind kind,
  required StockMovement movement,
}) {
  final businessId = ref.read(activeBusinessIdProvider);
  return runSheetFlow<_Step, MovementRemoved>(
    context,
    initial: const _Details(),
    step: (step) async {
      if (!context.mounted ||
          ref.read(activeBusinessIdProvider) != businessId) {
        return const SheetStep.done();
      }
      switch (step) {
        case _Details():
          final action = await showMovementDetailsSheet(
            context,
            kind: kind,
            movement: movement,
          );
          return action == MovementSheetAction.delete
              ? const SheetStep.next(_Delete())
              : const SheetStep.done();
        case _Delete():
          final result = await showWhileSameBusiness(
            context,
            () => confirmDeleteMovement(
              context,
              ref,
              kind: kind,
              movement: movement,
            ),
          );
          switch (result) {
            case MovementDeleted():
              return SheetStep.done((movement: movement, deleted: true));
            case MovementDeleteRefused(:final message, :final gone):
              if (context.mounted) {
                showUmoToast(context, message, error: true);
              }
              return gone
                  ? SheetStep.done((movement: movement, deleted: false))
                  : const SheetStep.next(_Details());
            case null:
              return const SheetStep.next(_Details());
          }
      }
    },
  );
}
