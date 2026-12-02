import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/widgets/passcode/passcode_sheet.dart';
import 'package:umo_bars_portal/features/inventory/suppliers/data/supplier_requests.dart';

enum SupplierDeleteResult {
  deleted,

  /// The server no longer has the supplier (404, deleted elsewhere).
  gone,
}

/// "Delete {name}?" on the passcode keypad (Canvas 4): the passcode is
/// checked, then DELETE /core/supplier/{id} runs in the same sheet under
/// "Deleting". Wrong passcodes, no connection and refusals stay in the
/// sheet's error line. Resolves to [SupplierDeleteResult.deleted] once the
/// server confirms, [SupplierDeleteResult.gone] when the sheet was closed
/// after a 404, and null on Cancel.
Future<SupplierDeleteResult?> confirmDeleteSupplier(
  BuildContext context,
  WidgetRef ref,
  Supplier supplier,
) async {
  final l10n = context.l10n;
  final repository = ref.read(supplierRepositoryProvider);
  var gone = false;
  Future<PasscodeCheck<bool>>? pending;
  final deleted = await showPasscodeSheet<bool>(
    context,
    title: l10n.deleteNameTitle(supplier.name),
    subtitle: l10n.supplierDeleteBody,
    onSubmit: (passcode) => pending = verifyPasscodeThen<bool>(
      ref,
      passcode,
      busyLabel: l10n.deleting,
      () async {
        try {
          await repository.delete(supplier.id);
          return const PasscodeCheck.accepted(true);
        } catch (error) {
          if (isOfflineError(error)) {
            return PasscodeCheck.offline(l10n.supplierDeleteOffline);
          }
          if (error is NotFoundException) {
            gone = true;
            return PasscodeCheck.failed(l10n.supplierGone);
          }
          final message = error is ApiException ? error.message : null;
          if (error is! ServerException && message != null) {
            return PasscodeCheck.failed(message);
          }
          return const PasscodeCheck.failed();
        }
      },
    ),
  );
  if (deleted == true) return SupplierDeleteResult.deleted;
  // A business switch can close the sheet while the delete is out: its
  // answer still decides, so a deleted supplier never comes back.
  if (pending case final check?) {
    try {
      if (await check is PasscodeAccepted<bool>) {
        return SupplierDeleteResult.deleted;
      }
    } catch (_) {
      // The sheet reported the failed check; nothing was deleted.
    }
  }
  return gone ? SupplierDeleteResult.gone : null;
}
