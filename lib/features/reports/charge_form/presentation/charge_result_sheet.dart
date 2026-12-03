import 'dart:async';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/message_sheet.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/features/reports/shared/data/loan_charges_data.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/rep_styles.dart';

/// What the result sheet's buttons ask for.
enum ChargeResultAction { viewCharged, close }

/// Canvas 6 ChargeResult / ChargeNone: some loans were skipped, or none
/// were charged. "Loans charged: N" (or "No loans charged"), the server's
/// Total charged when N > 0, the amber "Loans not charged: k" panel with
/// each loan and the server's reason, then View charged loans (N > 0) and
/// Close. Dismissing it is Close.
Future<ChargeResultAction> showChargeResultSheet(
  BuildContext context, {
  required LoanChargeResult result,
  required String Function(num amount) money,
}) async {
  final l10n = context.l10n;
  final charged = result.charges.length;
  if (charged == 0) unawaited(UmoHaptic.warning.play());
  final title = charged > 0
      ? l10n.repLoansCharged(charged)
      : l10n.repNoLoansCharged;
  final action = await showUmoMessageSheet<ChargeResultAction>(
    context,
    tone: charged > 0 ? MessageTone.done : MessageTone.blocked,
    title: title,
    layout: MessageSheetLayout.dialog,
    content: [
      if (charged > 0)
        _OutlinedTotal(
          label: l10n.repTotalCharged,
          value: money(result.totalCharged),
        ),
      if (result.skipped.isNotEmpty)
        _SkippedPanel(skipped: result.skipped, money: money),
    ],
    primary: charged > 0
        ? (
            label: l10n.repViewChargedLoans,
            value: ChargeResultAction.viewCharged,
          )
        : null,
    secondary: (label: l10n.close, value: ChargeResultAction.close),
  );
  return action ?? ChargeResultAction.close;
}

/// "Total charged" on the sheet: a white card with a 1 pt #E4E4E7 ring
/// instead of the shadow, padding 14 16; 17/22 label, 17/22 600 amount.
class _OutlinedTotal extends StatelessWidget {
  const _OutlinedTotal({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final large = umoLargeText(context);
    final amount = Text(value, style: UmoType.amount, softWrap: false);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: UmoColors.surface,
          borderRadius: BorderRadius.circular(UmoRadius.card),
          border: Border.all(color: UmoColors.hairline),
        ),
        child: large
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(label, style: UmoType.body),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: amount,
                  ),
                ],
              )
            : Row(
                spacing: 12,
                children: [
                  Expanded(child: Text(label, style: UmoType.body)),
                  amount,
                ],
              ),
      ),
    );
  }
}

/// The amber panel (r16, #FFFBEB, 1 pt #FDE68A ring, padding 12 14, gap
/// 10): `warning` 20 + "Loans not charged: k", then each loan's
/// "{client} · {voucher no.} · {amount}" (empty parts dropped) over the
/// server's reason. Each loan reads as one item.
class _SkippedPanel extends StatelessWidget {
  const _SkippedPanel({required this.skipped, required this.money});

  final List<SkippedLoan> skipped;
  final String Function(num amount) money;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: UmoColors.warningSubtle,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RepColors.warningRing),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Semantics(
            header: true,
            child: Row(
              spacing: 8,
              children: [
                const ExcludeSemantics(
                  child: Icon(
                    Symbols.warning_rounded,
                    size: 20,
                    color: UmoColors.warning,
                  ),
                ),
                Expanded(
                  child: Text(
                    l10n.repLoansNotCharged(skipped.length),
                    style: RepType.skippedTitle,
                  ),
                ),
              ],
            ),
          ),
          for (final loan in skipped)
            MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    [
                      if (loan.clientName.isNotEmpty) loan.clientName,
                      ?loan.voucherNo,
                      money(loan.amount),
                    ].join(' · '),
                    style: RepType.skippedLine,
                  ),
                  if (loan.reason.isNotEmpty)
                    Text(loan.reason, style: RepType.skippedReason),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
