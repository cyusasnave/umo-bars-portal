import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/finance/finance_changed.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_repository.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';

/// How DELETE /core/voucher/{id} ended.
sealed class VoucherDeleteOutcome {
  const VoucherDeleteOutcome();
}

final class VoucherDeleted extends VoucherDeleteOutcome {
  const VoucherDeleted();
}

/// 404: someone deleted it first. The details close with "Already deleted."
final class VoucherAlreadyGone extends VoucherDeleteOutcome {
  const VoucherAlreadyGone();
}

/// No connection: nothing changed; the passcode sheet stays.
final class VoucherDeleteOffline extends VoucherDeleteOutcome {
  const VoucherDeleteOffline();
}

/// Refused (409 loan charge, others): [message] shows under the dots.
final class VoucherDeleteRefused extends VoucherDeleteOutcome {
  const VoucherDeleteRefused(this.message);

  final String? message;
}

/// DELETE /core/voucher/{id}, sent once, never retried. Bumps nothing: the
/// details pop with a [VoucherRemoved] and [voucherDeletedIn] runs once they
/// are gone.
Future<VoucherDeleteOutcome> deleteVoucher(WidgetRef ref, String id) async {
  try {
    await ref.read(voucherRepositoryProvider).delete(id);
    return const VoucherDeleted();
  } catch (error) {
    if (isOfflineError(error)) return const VoucherDeleteOffline();
    if (error is NotFoundException) return const VoucherAlreadyGone();
    final message = error is ApiException ? error.message?.trim() : null;
    return VoucherDeleteRefused(
      message == null || message.isEmpty ? null : message,
    );
  }
}

/// What the details screen pops with after a delete (or a 404 on DELETE).
/// A list that closes the row first sets [claimed], then calls
/// [voucherDeletedIn] once the row has closed and [gone] has completed; an
/// unclaimed one is bumped by the details screen when [gone] completes.
class VoucherRemoved {
  VoucherRemoved(this.kind, this.id, this.gone);

  final VoucherKind kind;
  final String id;

  /// Completes once the details screen is disposed, so the bump can no
  /// longer re-read the deleted voucher.
  final Future<void> gone;

  bool claimed = false;
}

/// After a voucher was deleted and its details are gone: the kind's list
/// and count read again, and the money accounts' balances. Takes the
/// container because the screen that asks may already be disposed.
void voucherDeletedIn(ProviderContainer container, VoucherKind kind) {
  container.read(financeChangedProvider(kind.topic).notifier).bump();
  container.invalidate(ledgerAccountsProvider);
}
