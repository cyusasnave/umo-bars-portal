import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/features/home/application/out_of_stock.dart';
import 'package:umo_bars_portal/features/inventory/purchases/data/drafts_requests.dart';
import 'package:umo_bars_portal/features/inventory/purchases/data/purchases_requests.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/inventory_changed.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/purchase_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/items_line.dart';

/// How a delete or discard ended on the server.
sealed class PurchaseWriteOutcome {
  const PurchaseWriteOutcome();
}

final class PurchaseWriteDone extends PurchaseWriteOutcome {
  const PurchaseWriteDone();
}

/// No connection: nothing changed (stays in the passcode sheet).
final class PurchaseWriteOffline extends PurchaseWriteOutcome {
  const PurchaseWriteOffline();
}

/// Discard refused because part of the delivery was already sold (400):
/// the server's [message] goes on the "Can't discard" sheet.
final class DraftDiscardRefused extends PurchaseWriteOutcome {
  const DraftDiscardRefused(this.message);

  final String message;
}

/// The draft was completed (409) or removed (404) meanwhile: an error toast
/// with [message], then the list and count reload.
final class DraftGone extends PurchaseWriteOutcome {
  const DraftGone(this.message);

  final String? message;
}

/// Any other refusal: an error toast with the server's [message].
final class PurchaseWriteFailed extends PurchaseWriteOutcome {
  const PurchaseWriteFailed(this.message);

  final String? message;
}

String? _serverText(Object error) {
  final message = error is ApiException ? error.message?.trim() : null;
  return message == null || message.isEmpty ? null : message;
}

/// DELETE /core/voucher/{id}, sent once. Bumps nothing: see
/// [PurchaseRemoved] and [purchaseDeletedIn].
Future<PurchaseWriteOutcome> deletePurchase(WidgetRef ref, String id) =>
    _send(() => ref.read(purchasesRepositoryProvider).delete(id));

/// DELETE /core/purchase-draft/{id}, sent once. A success bumps the drafts
/// (list and badge), the products and Home's out-of-stock bell.
Future<PurchaseWriteOutcome> discardDraft(WidgetRef ref, String id) async {
  final outcome = await _send(
    () => ref.read(draftsRepositoryProvider).discard(id),
    draft: true,
  );
  if (outcome is PurchaseWriteDone || outcome is DraftGone) {
    ref.inventoryChanged({
      InventoryTopic.drafts,
      InventoryTopic.products,
    }, stockMoved: outcome is PurchaseWriteDone);
  }
  return outcome;
}

/// What the details screen pops with after a delete. An opener that closes
/// the row first [claimed]s it and bumps once its row has closed and [gone]
/// has completed; an unclaimed delete is bumped by the details screen when
/// [gone] completes.
class PurchaseRemoved {
  PurchaseRemoved(this.id, this.gone);

  final String id;

  /// Completes once the details screen is disposed, so a bump can no
  /// longer refetch the deleted voucher.
  final Future<void> gone;

  bool claimed = false;
}

/// After a purchase was deleted and its details screen is gone: the
/// Purchases list, the products, a draft completed into it, and Home's
/// out-of-stock bell. Takes the container because the screen that asks for
/// it may already be disposed.
void purchaseDeletedIn(ProviderContainer container) {
  for (final topic in const {
    InventoryTopic.purchases,
    InventoryTopic.drafts,
    InventoryTopic.products,
  }) {
    container.read(inventoryChangedProvider(topic).notifier).bump();
  }
  if (container.exists(outOfStockProvider)) {
    container.invalidate(outOfStockProvider);
  }
}

Future<PurchaseWriteOutcome> _send(
  Future<void> Function() call, {
  bool draft = false,
}) async {
  try {
    await call();
    return const PurchaseWriteDone();
  } catch (error) {
    if (isOfflineError(error)) return const PurchaseWriteOffline();
    if (draft) {
      if (error is BadRequestException) {
        final message = _serverText(error);
        if (message != null) return DraftDiscardRefused(message);
      }
      if (error is ConflictException || error is NotFoundException) {
        return DraftGone(_serverText(error));
      }
    }
    return PurchaseWriteFailed(_serverText(error));
  }
}

/// The passcode message's items: "2 pc Red Label 75 cl, 1 pc Absolut Vodka
/// 1 L", with the FULL purchased quantities (owner answer 2: the server
/// reverses all of it, even what went back to the supplier).
String purchaseStockItems(Purchase purchase) => purchase.items
    .map((i) => '${itemQuantityText(i.quantity, i.unit)} ${i.name}')
    .join(', ');

/// The discard message's items: "24 pc Primus 72 cl, 12 pc Fanta Orange".
String draftStockItems(PurchaseDraft draft) => draft.items
    .map((i) => '${itemQuantityText(i.quantity, i.unit)} ${i.displayName}')
    .join(', ');
