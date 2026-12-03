import 'package:flutter/widgets.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/pdf_preview/pdf_preview_sheet.dart';

/// The portal's ledger-groups guide (public/files/ledger-groups.pdf),
/// shipped with the app because the gateway doesn't serve it (critic 41).
const ledgerGroupsGuideAsset = 'assets/docs/ledger-groups.pdf';

/// Opens "Accounting ledger groups" in the PDF sheet with Share and Print:
/// the account sheet's link and every New account sheet's "Ledger groups".
/// The guide stays English, like slips.
Future<void> showLedgerGroupsGuide(BuildContext context) {
  final l10n = context.l10n;
  return showPdfPreviewSheet(
    context,
    title: l10n.finLedgerGroupsGuide,
    asset: ledgerGroupsGuideAsset,
    fileTitle: 'Ledger-groups',
    documentLabel: l10n.finLedgerGroupsGuide,
    emptyTitle: l10n.documentLoadFailed,
  );
}
