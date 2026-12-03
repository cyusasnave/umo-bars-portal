import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/passcode/passcode_sheet.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_models.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_rules.dart';
import 'package:umo_bars_portal/features/finance/vouchers/application/voucher_commands.dart';

/// What the More actions flow asks the details screen to do.
enum VoucherAction {
  /// Open this voucher's Activity.
  activity,

  /// The voucher was deleted: leave the details, toast, then bump the list.
  deleted,

  /// DELETE answered 404: leave the details with "Already deleted."
  alreadyGone,
}

/// The More actions rows, from the kind's scopes (hidden while they load):
/// Activity (VIEW_ACTIVITY_LOGS) and Delete (DELETE).
typedef VoucherActionGates = ({bool activity, bool delete});

VoucherActionGates watchVoucherActionGates(WidgetRef ref, VoucherKind kind) {
  final gates = kind.gates;
  return (
    activity: ref.watch(allowsProvider(gates.activity)) == true,
    delete: ref.watch(allowsProvider(gates.delete)) == true,
  );
}

extension VoucherActionGatesX on VoucherActionGates {
  /// The ⋯ button shows only when one of its rows is allowed.
  bool get any => activity || delete;
}

enum _Step { actions, passcode }

/// More actions (Canvas 5 DetActions): the grey sheet titled with the no.,
/// a card with Activity, then "Delete payment" / "Delete transfer". Delete
/// replaces it with the passcode sheet ("Delete PV-26?" and what the delete
/// undoes); Cancel brings the actions back. A refusal (a 409 loan charge)
/// or no connection stays in the passcode sheet under the dots. A business
/// switch ends the flow.
Future<VoucherAction?> runVoucherActions(
  BuildContext context,
  WidgetRef ref,
  Voucher voucher,
  VoucherKind kind,
  VoucherActionGates gates, {
  required String currency,
}) {
  final businessId = ref.read(activeBusinessIdProvider);
  return runSheetFlow<_Step, VoucherAction>(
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
            () => _showActionsSheet(context, voucher, kind, gates),
          );
          return switch (picked) {
            null => const SheetStep.done(),
            VoucherAction.deleted => const SheetStep.next(_Step.passcode),
            final action => SheetStep.done(action),
          };
        case _Step.passcode:
          final outcome = await _confirmDelete(
            context,
            ref,
            voucher,
            kind,
            currency,
          );
          return switch (outcome) {
            null => const SheetStep.next(_Step.actions),
            VoucherDeleted() => const SheetStep.done(VoucherAction.deleted),
            VoucherAlreadyGone() => const SheetStep.done(
              VoucherAction.alreadyGone,
            ),
            _ => const SheetStep.done(),
          };
      }
    },
  );
}

/// The passcode sheet's line: what the delete undoes, the credit-sale
/// warning for a receipt the server recorded for a sale (owner, 2/12), then
/// "Enter your passcode."
String voucherDeleteMessage(
  AppLocalizations l10n,
  Voucher voucher,
  VoucherKind kind,
  String currency,
) {
  final amount = formatMoney(voucher.amount, currency: currency);
  final consequence = switch (kind) {
    VoucherKind.payment => l10n.finDeleteMadeLine(amount, voucher.account),
    VoucherKind.receipt => l10n.finDeleteReceivedLine(amount, voucher.account),
    VoucherKind.contra => l10n.finDeleteTransferLine(
      amount,
      voucher.account,
      voucher.ledger,
    ),
  };
  String? warning;
  if (isCreditSalePayment(voucher)) {
    final party = voucher.partyName?.trim() ?? '';
    final sale = creditSaleNo(voucher);
    warning = sale == null
        ? l10n.finDeleteCreditSaleNoSaleLine(party)
        : l10n.finDeleteCreditSaleLine(party, sale);
  }
  return [consequence, ?warning, l10n.finEnterPasscode].join(' ');
}

Future<VoucherDeleteOutcome?> _confirmDelete(
  BuildContext context,
  WidgetRef ref,
  Voucher voucher,
  VoucherKind kind,
  String currency,
) {
  final l10n = context.l10n;
  final offline = kind == VoucherKind.contra
      ? l10n.finTransferDeleteOffline
      : l10n.finPaymentDeleteOffline;
  return showPasscodeSheet<VoucherDeleteOutcome>(
    context,
    title: l10n.deleteNameTitle(voucher.no),
    subtitle: voucherDeleteMessage(l10n, voucher, kind, currency),
    onSubmit: (passcode) => verifyPasscodeThen<VoucherDeleteOutcome>(
      ref,
      passcode,
      busyLabel: l10n.deleting,
      () async {
        final outcome = await deleteVoucher(ref, voucher.id);
        return switch (outcome) {
          VoucherDeleted() => PasscodeCheck.accepted(outcome),
          // No success haptic: nothing was deleted here.
          VoucherAlreadyGone() => PasscodeCheck.handOff(outcome),
          VoucherDeleteOffline() => PasscodeCheck.offline(offline),
          VoucherDeleteRefused(:final message) => PasscodeCheck.failed(message),
        };
      },
    ),
  );
}

/// Resolves to the tapped row ([VoucherAction.deleted] stands for the
/// Delete link here), or null.
Future<VoucherAction?> _showActionsSheet(
  BuildContext context,
  Voucher voucher,
  VoucherKind kind,
  VoucherActionGates gates,
) {
  return showUmoSheet<VoucherAction>(
    context,
    title: voucher.no,
    grey: true,
    padding: EdgeInsets.zero,
    child: Builder(
      builder: (context) {
        final l10n = context.l10n;
        void pick(VoucherAction action) => Navigator.of(context).pop(action);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (gates.activity)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: UmoGroupedCard(
                  children: [
                    UmoListRow(
                      title: l10n.activityTitle,
                      leading: const RowIcon.plain(Symbols.history_rounded),
                      chevron: true,
                      minHeight: 60,
                      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
                      onTap: () => pick(VoucherAction.activity),
                    ),
                  ],
                ),
              ),
            if (gates.delete)
              Padding(
                padding: EdgeInsets.fromLTRB(16, gates.activity ? 8 : 0, 16, 0),
                child: UmoDestructiveLink(
                  label: kind.deleteLabel(l10n),
                  icon: Symbols.delete_rounded,
                  onPressed: () => pick(VoucherAction.deleted),
                ),
              ),
          ],
        );
      },
    ),
  );
}
