import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/passcode/passcode_sheet.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/inventory_changed.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/data/return_models.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/data/return_requests.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/presentation/return_items.dart';

/// "Delete this return?" on the passcode keypad: the passcode is checked,
/// then DELETE /core/stock-return/{id} runs in the same sheet under
/// "Deleting". Wrong passcodes, no connection and refusals stay in the
/// sheet's error line. A 404 means it is already gone (its items went back
/// then), so it counts as deleted. True once deleted; null on Cancel.
///
/// After a delete the purchases, products and Home's bell are refreshed;
/// the Supplier returns list refreshes itself once the row has left.
Future<bool?> confirmDeleteReturn(
  BuildContext context,
  WidgetRef ref,
  StockReturn ret,
) async {
  final l10n = context.l10n;
  final repository = ref.read(supplierReturnRepositoryProvider);
  Future<PasscodeCheck<bool>>? pending;
  var deleted = await showPasscodeSheet<bool>(
    context,
    title: l10n.returnDeleteTitle,
    subtitle: l10n.returnDeleteBody(returnDeleteItems(ret)),
    onSubmit: (passcode) => pending = verifyPasscodeThen<bool>(
      ref,
      passcode,
      busyLabel: l10n.deleting,
      () async {
        try {
          await repository.delete(ret.id);
          return const PasscodeCheck.accepted(true);
        } on NotFoundException {
          return const PasscodeCheck.accepted(true);
        } catch (error) {
          if (isOfflineError(error)) return const PasscodeCheck.offline();
          if (error is ApiException &&
              error is! ServerException &&
              error is! NetworkException) {
            return PasscodeCheck.failed(error.message);
          }
          return const PasscodeCheck.failed();
        }
      },
    ),
  );
  // A business switch closed the sheet while the delete was out: the
  // server's answer still decides.
  if (deleted != true) {
    if (pending case final check?) {
      try {
        deleted = await check is PasscodeAccepted<bool>;
      } catch (_) {
        deleted = false;
      }
    }
  }
  if (deleted != true) return null;
  if (context.mounted) {
    ref.inventoryChanged({
      InventoryTopic.purchases,
      InventoryTopic.products,
    }, stockMoved: true);
  }
  return true;
}
