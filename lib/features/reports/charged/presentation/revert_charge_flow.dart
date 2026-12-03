import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/fields/text_area.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/message_sheet.dart';
import 'package:umo_bars_portal/core/widgets/passcode/passcode_sheet.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/reports/charged/application/revert_charge.dart';
import 'package:umo_bars_portal/features/reports/charged/presentation/charged_detail_sheet.dart';
import 'package:umo_bars_portal/features/reports/charged/presentation/charged_rows.dart';
import 'package:umo_bars_portal/features/reports/shared/data/loan_charges_data.dart';
import 'package:umo_bars_portal/features/reports/shared/data/reports_changed.dart';
import 'package:umo_bars_portal/features/reports/shared/data/reports_repository.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/rep_styles.dart';

export 'package:umo_bars_portal/features/reports/charged/application/revert_charge.dart'
    show RevertDone, RevertGone, RevertOutcome;

/// The revert reason's cap (`@Size(max=255)` on the server).
const kRevertReasonMax = 255;

sealed class _Step {
  const _Step();
}

final class _Details extends _Step {
  const _Details();
}

/// [notice]: the server's refusal, shown above Revert charge.
final class _Revert extends _Step {
  const _Revert([this.notice]);

  final String? notice;
}

final class _Passcode extends _Step {
  const _Passcode();
}

/// Details → "Revert this charge?" → passcode, one sheet at a time (Canvas
/// 6 ChargedDetail, ChargedRevert, ChargedPasscode). Resolves to
/// [RevertDone] after a revert (Client loans is already told; the caller
/// lets the row leave, then bumps `reportsChanged(chargedLoans)` and shows
/// "Charge reverted successfully."), to [RevertGone] when it was reverted
/// elsewhere or is gone (both tabs and Client loans are told; the caller
/// shows the server's text), or null.
///
/// - Revert charge (only with [canRevert], active charges) opens the revert
///   sheet with an empty reason; its Cancel brings the details back.
/// - The passcode's Cancel brings the revert sheet back with the reason; a
///   scrim, swipe or Back closes the flow.
/// - A refusal brings the revert sheet back with the server's text and the
///   reason; no connection, a failure without text, or an unknown outcome
///   ("We couldn't confirm…", both lists reload behind) stay in the
///   passcode sheet. Nothing is retried.
/// - A business switch closes whatever is open.
Future<RevertOutcome?> runChargedFlow(
  BuildContext context,
  WidgetRef ref, {
  required LoanCharge charge,
  required bool canRevert,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final businessId = ref.read(activeBusinessIdProvider);
  final reason = TextEditingController();
  bool switched() => container.read(activeBusinessIdProvider) != businessId;

  void told(Iterable<ReportTopic> topics) {
    for (final topic in topics) {
      container.read(reportsChangedProvider(topic).notifier).bump();
    }
  }

  try {
    return await runSheetFlow<_Step, RevertOutcome>(
      context,
      initial: const _Details(),
      step: (step) async {
        if (!context.mounted || switched()) return const SheetStep.done();
        switch (step) {
          case _Details():
            final revert = await showWhileSameBusiness(
              context,
              () => showChargedDetailSheet(
                context,
                charge: charge,
                canRevert: canRevert,
              ),
            );
            if (revert != true) return const SheetStep.done();
            reason.clear();
            return const SheetStep.next(_Revert());
          case _Revert(:final notice):
            final go = await showWhileSameBusiness(
              context,
              () => _showRevertSheet(
                context,
                charge: charge,
                currency: container.read(currencyCodeProvider),
                reason: reason,
                notice: notice,
              ),
            );
            return switch (go) {
              true => const SheetStep.next(_Passcode()),
              false => const SheetStep.next(_Details()),
              null => const SheetStep.done(),
            };
          case _Passcode():
            var cancelled = false;
            final outcome = await showWhileSameBusiness(
              context,
              () => _confirmRevert(
                context,
                ref,
                charge: charge,
                currency: container.read(currencyCodeProvider),
                reason: reason,
                told: told,
                onCancel: () => cancelled = true,
              ),
            );
            switch (outcome) {
              case RevertDone() || RevertGone():
                return SheetStep.done(outcome);
              case RevertRefused(:final message):
                unawaited(UmoHaptic.error.play());
                return SheetStep.next(_Revert(message));
              default:
                return !cancelled || switched()
                    ? const SheetStep.done()
                    : const SheetStep.next(_Revert());
            }
        }
      },
    );
  } finally {
    // The text area may still be on a closing sheet.
    unawaited(umoSheetsClosed().then((_) => reason.dispose()));
  }
}

/// "Revert this charge?" (ChargedRevert): the body, the client and
/// "{server} · {sale} · {amount}" panel, Reason · optional (255), the
/// server's refusal when there is one, then the red Revert charge and
/// Cancel. True for Revert charge, false for Cancel, null when dismissed.
Future<bool?> _showRevertSheet(
  BuildContext context, {
  required LoanCharge charge,
  required String currency,
  required TextEditingController reason,
  String? notice,
}) {
  final l10n = context.l10n;
  return showUmoMessageSheet<bool>(
    context,
    layout: MessageSheetLayout.dialog,
    title: l10n.repRevertTitle,
    body: l10n.repRevertBody,
    primaryKind: UmoButtonKind.destructive,
    primary: (label: l10n.repRevertCharge, value: true),
    secondary: (label: l10n.cancel, value: false),
    content: [
      _SummaryPanel(
        client: charge.clientName,
        summary: chargeSummaryText(charge, currency: currency),
      ),
      UmoTextArea(
        label: l10n.repReasonOptional,
        semanticLabel: l10n.repReasonA11y,
        placeholder: l10n.repReasonPlaceholder,
        controller: reason,
        maxLength: kRevertReasonMax,
      ),
      if (notice != null) InlineNotice(body: notice),
    ],
  );
}

/// The passcode sheet ("Confirm your passcode", "Revert RWF 31,500 charged
/// to Olivier Habimana. …"), then POST /core/loan-charge/revert in the same
/// sheet under "Reverting". [told] reloads the lists a write may have
/// changed, whatever the flow does next.
Future<RevertOutcome?> _confirmRevert(
  BuildContext context,
  WidgetRef ref, {
  required LoanCharge charge,
  required String currency,
  required TextEditingController reason,
  required void Function(Iterable<ReportTopic> topics) told,
  required VoidCallback onCancel,
}) {
  final l10n = context.l10n;
  final repository = ref.read(reportsRepositoryProvider);
  return showPasscodeSheet<RevertOutcome>(
    context,
    title: l10n.repRevertPasscodeTitle,
    subtitle: l10n.repRevertPasscodeBody(
      formatMoney(charge.amount, currency: currency),
      charge.employeeName ?? '-',
    ),
    onCancel: onCancel,
    onSubmit: (passcode) => verifyPasscodeThen<RevertOutcome>(
      ref,
      passcode,
      busyLabel: l10n.repReverting,
      () async {
        final outcome = await revertCharge(
          repository,
          charge.id,
          reason: reason.text,
        );
        switch (outcome) {
          case RevertDone():
            told(const [ReportTopic.clientLoans]);
            return PasscodeCheck.accepted(outcome);
          case RevertGone():
            told(ReportTopic.values);
            return PasscodeCheck.handOff(outcome);
          case RevertRefused():
            return PasscodeCheck.handOff(outcome);
          case RevertOffline():
            return const PasscodeCheck.offline();
          case RevertUnknown():
            told(ReportTopic.values);
            return PasscodeCheck.failed(l10n.formUnknownOutcome);
          case RevertFailed():
            return const PasscodeCheck.failed();
        }
      },
    ),
  );
}

/// The revert sheet's summary (r14, #F4F4F5, padding 12 14, gap 2): the
/// client 17/22 600 over "{server} · {sale} · {amount}" 15/20 #52525B
/// tabular. Both wrap.
class _SummaryPanel extends StatelessWidget {
  const _SummaryPanel({required this.client, required this.summary});

  final String client;
  final String summary;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: RepColors.panel,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            Text(client, style: UmoType.bodySemibold),
            Text(
              summary,
              style: UmoType.meta.copyWith(
                color: UmoColors.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
