import 'package:flutter/widgets.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/message_sheet.dart';

/// "Can’t discard PD-12" (Canvas 4 DraftRefused): the block tile, the
/// server's message followed by "Complete it instead. Nothing was
/// changed.", Complete purchase and Close. Resolves to true for Complete
/// purchase. Without [canComplete] (no CREATE) only Close is offered.
///
/// Open it from a `runSheetFlow` step, in place of the passcode sheet.
Future<bool> showDraftRefusedSheet(
  BuildContext context, {
  required String reference,
  required String message,
  required bool canComplete,
}) async {
  final l10n = context.l10n;
  final close = (label: l10n.close, value: false);
  final picked = await showUmoMessageSheet<bool>(
    context,
    tone: MessageTone.blocked,
    title: l10n.draftRefusedTitle(reference),
    body: l10n.draftRefusedBody(message),
    primary: canComplete ? (label: l10n.draftComplete, value: true) : close,
    secondary: canComplete ? close : null,
  );
  return picked ?? false;
}
