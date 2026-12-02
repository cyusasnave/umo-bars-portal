import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/widgets/passcode/passcode_sheet.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/inventory/purchases/application/purchase_commands.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/purchase_models.dart';

/// What the More actions flow asks the details screen to do.
enum PurchaseAction {
  /// Open New supplier return with this purchase's number.
  returnToSupplier,

  /// Open this purchase's Activity.
  activity,

  /// The purchase was deleted: leave the details, then bump the lists.
  deleted,
}

/// The rows the More actions sheet may show, from the scopes (hidden while
/// they load): Return to supplier (READ and CREATE
/// /inventory/supplier-returns), Activity (VIEW_ACTIVITY_LOGS), Delete
/// purchase (DELETE).
typedef PurchaseActionGates = ({bool returns, bool activity, bool delete});

PurchaseActionGates watchPurchaseActionGates(WidgetRef ref) => (
  returns:
      ref.watch(allowsCreateProvider(InventoryGates.newSupplierReturn)) == true,
  activity: ref.watch(allowsProvider(InventoryGates.purchaseActivity)) == true,
  delete: ref.watch(allowsProvider(InventoryGates.purchaseDelete)) == true,
);

extension PurchaseActionGatesX on PurchaseActionGates {
  /// The ⋯ button shows only when one of its rows is allowed.
  bool get any => returns || activity || delete;
}

enum _Step { actions, passcode }

/// More actions (Canvas 4): the grey sheet titled with the number, a card
/// of Return to supplier and Activity, then Delete purchase. Delete
/// replaces it with the passcode sheet ("Delete PUV-45?", the FULL
/// quantities that leave stock, owner answer 2); Cancel brings the actions
/// back. A refusal with a server message closes the passcode sheet with an
/// error toast; nothing changes. A business switch ends the flow.
Future<PurchaseAction?> runPurchaseActions(
  BuildContext context,
  WidgetRef ref,
  Purchase purchase,
  PurchaseActionGates gates,
) {
  final businessId = ref.read(activeBusinessIdProvider);
  return runSheetFlow<_Step, PurchaseAction>(
    context,
    initial: _Step.actions,
    step: (step) async {
      if (ref.read(activeBusinessIdProvider) != businessId) {
        return const SheetStep.done();
      }
      switch (step) {
        case _Step.actions:
          final picked = await showWhileSameBusiness(
            context,
            () => _showActionsSheet(context, purchase, gates),
          );
          return switch (picked) {
            null => const SheetStep.done(),
            PurchaseAction.deleted => const SheetStep.next(_Step.passcode),
            final action => SheetStep.done(action),
          };
        case _Step.passcode:
          final outcome = await _confirmDelete(context, ref, purchase);
          switch (outcome) {
            case null:
              return const SheetStep.next(_Step.actions);
            case PurchaseWriteDone():
              return const SheetStep.done(PurchaseAction.deleted);
            case PurchaseWriteFailed(:final message):
              if (context.mounted && message != null) {
                showUmoToast(context, message, error: true);
              }
              return const SheetStep.done();
            default:
              return const SheetStep.done();
          }
      }
    },
  );
}

Future<PurchaseWriteOutcome?> _confirmDelete(
  BuildContext context,
  WidgetRef ref,
  Purchase purchase,
) {
  final l10n = context.l10n;
  return showPasscodeSheet<PurchaseWriteOutcome>(
    context,
    title: l10n.deleteNameTitle(purchase.no),
    subtitle: l10n.stockComesBackOut(purchaseStockItems(purchase)),
    onSubmit: (passcode) => verifyPasscodeThen<PurchaseWriteOutcome>(
      ref,
      passcode,
      busyLabel: l10n.deleting,
      () async {
        final outcome = await deletePurchase(ref, purchase.id);
        return switch (outcome) {
          PurchaseWriteDone() => PasscodeCheck.accepted(outcome),
          PurchaseWriteOffline() => const PasscodeCheck.offline(),
          PurchaseWriteFailed(message: null) => const PasscodeCheck.failed(),
          _ => PasscodeCheck.handOff(outcome),
        };
      },
    ),
  );
}

/// The sheet resolves to the tapped row ([PurchaseAction.deleted] stands
/// for "Delete purchase" here), or null.
Future<PurchaseAction?> _showActionsSheet(
  BuildContext context,
  Purchase purchase,
  PurchaseActionGates gates,
) {
  return showUmoSheet<PurchaseAction>(
    context,
    title: purchase.no,
    grey: true,
    padding: EdgeInsets.zero,
    child: Builder(
      builder: (context) {
        final l10n = context.l10n;
        void pick(PurchaseAction action) => Navigator.of(context).pop(action);
        final rows = [
          if (gates.returns)
            UmoListRow(
              title: l10n.purchaseReturnToSupplier,
              leading: const RowIcon.plain(Symbols.assignment_return_rounded),
              chevron: true,
              minHeight: 60,
              padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
              onTap: () => pick(PurchaseAction.returnToSupplier),
            ),
          if (gates.activity)
            UmoListRow(
              title: l10n.activityTitle,
              leading: const RowIcon.plain(Symbols.history_rounded),
              chevron: true,
              minHeight: 60,
              padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
              onTap: () => pick(PurchaseAction.activity),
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
                  label: l10n.purchaseDelete,
                  icon: Symbols.delete_rounded,
                  onPressed: () => pick(PurchaseAction.deleted),
                ),
              ),
          ],
        );
      },
    ),
  );
}
