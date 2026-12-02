import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/widgets/info_card.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/purchase_models.dart';

/// Complete mode's card under the title: phone_iphone 20 #B45309 and
/// "Completing purchase PD-12, recorded in the bar app by Jean Niyonzima.
/// Stock was already added; …" (the portal's sentence without a name).
class DraftNotice extends StatelessWidget {
  const DraftNotice({super.key, required this.draft});

  final PurchaseDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = draft.creatorName;
    return InfoCard(
      icon: Symbols.phone_iphone_rounded,
      text: name == null
          ? l10n.draftNoticePlain(draft.referenceNo)
          : l10n.draftNotice(draft.referenceNo, name),
    );
  }
}

/// Back to the Pending tab the form was opened from.
void backToPendingPurchases(BuildContext context) {
  final navigator = Navigator.of(context);
  if (navigator.canPop()) {
    navigator.pop();
  } else {
    context.go(Routes.purchasesOn(Routes.purchasesTabPending));
  }
}

/// The draft was completed meanwhile (portal): "This purchase was already
/// completed as PUV-46", a "View purchase" link to its details and "Back
/// to pending purchases".
class CompletedDraftView extends StatelessWidget {
  const CompletedDraftView({
    super.key,
    required this.voucherNo,
    this.voucherId,
  });

  final String voucherNo;
  final String? voucherId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final id = voucherId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InfoCard(
          icon: Symbols.check_circle_rounded,
          iconColor: UmoColors.glyphGreen,
          text: l10n.draftAlreadyCompleted(voucherNo),
        ),
        if (id != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: UmoTextButton(
              label: l10n.viewPurchase,
              icon: Symbols.receipt_long_rounded,
              fontSize: 15,
              padding: const EdgeInsets.only(left: 4, right: 8),
              onPressed: () => context.go(Routes.purchase(id)),
            ),
          )
        else
          const SizedBox(height: 12),
        UmoButton(
          label: l10n.backToPendingPurchases,
          kind: UmoButtonKind.secondary,
          onPressed: () => backToPendingPurchases(context),
        ),
      ],
    );
  }
}
