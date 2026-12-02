import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/info_card.dart';
import 'package:umo_bars_portal/core/widgets/passcode/passcode_sheet.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/inventory/purchases/application/purchase_commands.dart';
import 'package:umo_bars_portal/features/inventory/purchases/presentation/draft_refused_sheet.dart';
import 'package:umo_bars_portal/features/inventory/purchases/presentation/purchase_rows.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/purchase_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/items_line.dart';

/// How the pending purchase flow ended.
enum DraftFlowResult {
  /// The draft is gone (row leaves, "Purchase discarded and stock
  /// reversed." already shown).
  discarded,

  /// Complete purchase was chosen: open the form for this draft.
  complete,
}

enum _Choice { complete, discard }

sealed class _Step {
  const _Step();
}

class _Sheet extends _Step {
  const _Sheet();
}

class _Passcode extends _Step {
  const _Passcode();
}

class _Refused extends _Step {
  const _Refused(this.message);

  final String message;
}

/// The pending purchase flow, one sheet at a time: the draft sheet, then on
/// Discard the passcode sheet (Cancel goes back to the draft sheet), and on
/// a 400 "already sold" the "Can’t discard" sheet in its place. A 409 or
/// 404 shows the server's message as an error toast; the list and badge
/// reload through `inventoryChanged(drafts)`. A business switch ends it.
///
/// Resolves to [DraftFlowResult.complete] (the caller pushes
/// `Routes.purchaseComplete(draft.id)`), [DraftFlowResult.discarded], or
/// null.
Future<DraftFlowResult?> runDraftFlow(
  BuildContext context,
  WidgetRef ref,
  PurchaseDraft draft,
) async {
  final businessId = ref.read(activeBusinessIdProvider);
  final canComplete =
      ref.read(allowsProvider(InventoryGates.purchaseCreate)) == true;
  final canDiscard =
      ref.read(allowsProvider(InventoryGates.purchaseDelete)) == true;
  final result = await runSheetFlow<_Step, DraftFlowResult>(
    context,
    initial: const _Sheet(),
    step: (step) async {
      if (ref.read(activeBusinessIdProvider) != businessId) {
        return const SheetStep.done();
      }
      switch (step) {
        case _Sheet():
          final choice = await showWhileSameBusiness(
            context,
            () => _showDraftSheet(
              context,
              draft,
              canComplete: canComplete,
              canDiscard: canDiscard,
            ),
          );
          return switch (choice) {
            _Choice.complete => const SheetStep.done(DraftFlowResult.complete),
            _Choice.discard => const SheetStep.next(_Passcode()),
            null => const SheetStep.done(),
          };
        case _Passcode():
          final outcome = await _confirmDiscard(context, ref, draft);
          switch (outcome) {
            case null:
              return const SheetStep.next(_Sheet());
            case PurchaseWriteDone():
              return const SheetStep.done(DraftFlowResult.discarded);
            case DraftDiscardRefused(:final message):
              return SheetStep.next(_Refused(message));
            case DraftGone(:final message):
              if (context.mounted) {
                showUmoToast(
                  context,
                  message ?? context.l10n.draftGoneToast,
                  error: true,
                );
              }
              return const SheetStep.done();
            case PurchaseWriteOffline() || PurchaseWriteFailed():
              return const SheetStep.done();
          }
        case _Refused(:final message):
          final complete = await showWhileSameBusiness(
            context,
            () => showDraftRefusedSheet(
              context,
              reference: draft.referenceNo,
              message: message,
              canComplete: canComplete,
            ),
          );
          return SheetStep.done(
            complete == true ? DraftFlowResult.complete : null,
          );
      }
    },
  );
  if (result == DraftFlowResult.discarded && context.mounted) {
    showUmoToast(context, context.l10n.draftDiscardedToast);
  }
  return result;
}

/// "Discard PD-12?" with "Its stock comes back out: 24 pc Primus 72 cl, …"
/// on the keypad; the discard runs in the same sheet under "Discarding".
/// Null on Cancel. A refusal, a gone draft or a failure closes the sheet
/// with its outcome (handed off); no connection stays in the sheet.
Future<PurchaseWriteOutcome?> _confirmDiscard(
  BuildContext context,
  WidgetRef ref,
  PurchaseDraft draft,
) {
  final l10n = context.l10n;
  return showPasscodeSheet<PurchaseWriteOutcome>(
    context,
    title: l10n.draftDiscardTitle(draft.referenceNo),
    subtitle: l10n.stockComesBackOut(draftStockItems(draft)),
    onSubmit: (passcode) => verifyPasscodeThen<PurchaseWriteOutcome>(
      ref,
      passcode,
      busyLabel: l10n.draftDiscarding,
      () async {
        final outcome = await discardDraft(ref, draft.id);
        return switch (outcome) {
          PurchaseWriteDone() => PasscodeCheck.accepted(outcome),
          PurchaseWriteOffline() => const PasscodeCheck.offline(),
          PurchaseWriteFailed(:final message) => PasscodeCheck.failed(message),
          DraftDiscardRefused() ||
          DraftGone() => PasscodeCheck.handOff(outcome),
        };
      },
    ),
  );
}

/// The grey pending purchase sheet (Canvas 4 DraftSheet): the reference as
/// title, "Today 17:40 · recorded by …", the note, the items with their
/// Total, then Complete purchase (CREATE) and Discard (DELETE).
Future<_Choice?> _showDraftSheet(
  BuildContext context,
  PurchaseDraft draft, {
  required bool canComplete,
  required bool canDiscard,
}) {
  final hasFooter = canComplete || canDiscard;
  return showUmoSheet<_Choice>(
    context,
    title: draft.referenceNo,
    grey: true,
    child: _DraftBody(draft: draft),
    footer: hasFooter
        ? Builder(
            builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
                if (canComplete)
                  UmoButton(
                    label: context.l10n.draftComplete,
                    onPressed: () =>
                        Navigator.of(context).pop(_Choice.complete),
                  ),
                if (canDiscard)
                  UmoDestructiveLink(
                    label: context.l10n.draftDiscard,
                    icon: Symbols.delete_rounded,
                    onPressed: () => Navigator.of(context).pop(_Choice.discard),
                  ),
              ],
            ),
          )
        : null,
  );
}

class _DraftBody extends ConsumerWidget {
  const _DraftBody({required this.draft});

  final PurchaseDraft draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = ref.watch(businessDateProvider);
    final currency = ref.watch(currencyCodeProvider);
    final meta = pendingMeta(context, draft, today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        if (meta.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(meta, style: UmoType.metaTabular),
          ),
        InfoCard(icon: Symbols.info_rounded, text: l10n.draftSheetNote),
        DetailCard(
          children: [
            for (final item in draft.items)
              LineItemRow(
                name: item.displayName,
                hint: l10n.itemsLine(
                  itemQuantityText(item.quantity, item.unit),
                  formatMoney(item.unitCost, currency: currency),
                ),
                amount: formatMoney(item.totalAmount, currency: currency),
              ),
            SummaryLine(
              label: l10n.total,
              amount: formatMoney(draft.totalAmount, currency: currency),
              emphasis: true,
            ),
          ],
        ),
      ],
    );
  }
}
