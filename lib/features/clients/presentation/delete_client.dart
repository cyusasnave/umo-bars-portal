import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/passcode/passcode_sheet.dart';
import 'package:umo_bars_portal/features/clients/data/client_models.dart';
import 'package:umo_bars_portal/features/clients/data/client_repository.dart';

enum ClientDeleteResult {
  deleted,

  /// The server no longer has the client (404, deleted elsewhere).
  gone,
}

/// "Delete {name}?" on the passcode keypad (Canvas 3): the passcode is
/// checked, then DELETE /core/client/{id} runs in the same sheet under
/// "Deleting". Wrong passcodes, no connection and refusals stay in the
/// sheet's error line; nothing is deleted then. Resolves to
/// [ClientDeleteResult.deleted] once the server confirms, to
/// [ClientDeleteResult.gone] when the sheet was closed after a 404, and to
/// null on Cancel.
///
/// The sheet can't be dismissed while busy, but a business switch still
/// closes it: a delete already out then decides the result, so a client the
/// server deleted never comes back in its Client sheet.
Future<ClientDeleteResult?> confirmDeleteClient(
  BuildContext context,
  WidgetRef ref,
  Client client,
) async {
  final l10n = context.l10n;
  final repository = ref.read(clientRepositoryProvider);
  var gone = false;
  Future<PasscodeCheck<bool>>? pending;
  final deleted = await showPasscodeSheet<bool>(
    context,
    title: l10n.clientDeleteTitle(client.name),
    subtitle: l10n.clientDeleteBody,
    onSubmit: (passcode) => pending = verifyPasscodeThen<bool>(
      ref,
      passcode,
      busyLabel: l10n.clientDeleting,
      () async {
        try {
          await repository.delete(client.id);
          return const PasscodeCheck.accepted(true);
        } catch (error) {
          if (isOfflineError(error)) {
            return PasscodeCheck.offline(l10n.clientDeleteOffline);
          }
          if (error is NotFoundException) {
            gone = true;
            return PasscodeCheck.failed(l10n.clientGone);
          }
          // "This record is system-generated…", "You don't have access…"
          if (error is ForbiddenException) {
            return PasscodeCheck.failed(error.message);
          }
          return const PasscodeCheck.failed();
        }
      },
    ),
  );
  if (deleted == true) return ClientDeleteResult.deleted;
  if (pending case final check?) {
    try {
      if (await check is PasscodeAccepted<bool>) {
        return ClientDeleteResult.deleted;
      }
    } catch (_) {
      // The sheet reports a failed check itself; nothing was deleted.
    }
  }
  return gone ? ClientDeleteResult.gone : null;
}
