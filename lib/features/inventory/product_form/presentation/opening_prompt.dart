import 'package:flutter/widgets.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/message_sheet.dart';
import 'package:umo_bars_portal/features/inventory/product_form/application/product_form_controller.dart';

enum OpeningPromptChoice { setNow, later }

/// "Set opening stock for this product?" (or "… for the new variants?")
/// over the saved form: the green check tile, "Set opening stock" and "Do
/// it later". A scrim tap, swipe down or Android back is "Do it later": the
/// product is already saved.
Future<OpeningPromptChoice> showOpeningPrompt(
  BuildContext context, {
  required OpeningPromptKind kind,
  required String name,
}) async {
  final l10n = context.l10n;
  final choice = await showUmoMessageSheet<OpeningPromptChoice>(
    context,
    tone: MessageTone.success,
    title: kind == OpeningPromptKind.variants
        ? l10n.openingPromptVariantsTitle
        : l10n.openingPromptTitle,
    body: kind == OpeningPromptKind.variants
        ? l10n.openingPromptVariantsBody
        : l10n.openingPromptBody(name),
    primary: (label: l10n.productSetOpening, value: OpeningPromptChoice.setNow),
    secondary: (
      label: l10n.openingPromptLater,
      value: OpeningPromptChoice.later,
    ),
  );
  return choice ?? OpeningPromptChoice.later;
}
