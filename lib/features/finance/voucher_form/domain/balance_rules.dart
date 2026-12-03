import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';

// The before → after maths of the voucher form (critic 33, 34), in one
// place. Balances are debit-positive, as GET /core/ledger/accounts sends
// them; signs are never flipped.

/// A voucher form's two pickers: the voucher's `ledger` (Payment for,
/// Payment from, From account) and its `account` (Payment mode, To account).
enum VoucherSlot { ledger, account }

/// What a voucher does to money accounts: its [kind], [amount] (a payment's
/// particulars total) and the ids in its two slots.
@immutable
class VoucherMoney {
  const VoucherMoney({
    required this.kind,
    required this.amount,
    this.ledgerId,
    this.accountId,
  });

  final VoucherKind kind;
  final num amount;
  final String? ledgerId;
  final String? accountId;

  String? idIn(VoucherSlot slot) =>
      slot == VoucherSlot.ledger ? ledgerId : accountId;
}

/// Whether [slot] of [kind] holds a money account with a balance: Payment
/// mode, From and To. Payment for / Payment from are ledgers, whose
/// balances the server never computes.
bool slotHasBalance(VoucherKind kind, VoucherSlot slot) =>
    slot == VoucherSlot.account || kind == VoucherKind.contra;

/// The effect of [amount] on the account in [slot]: received Payment mode
/// +, made Payment mode −, transfer From − and To +; ledgers 0.
num roleEffect(VoucherKind kind, VoucherSlot slot, num amount) =>
    switch ((kind, slot)) {
      (VoucherKind.payment, VoucherSlot.account) => -amount,
      (VoucherKind.receipt, VoucherSlot.account) => amount,
      (VoucherKind.contra, VoucherSlot.ledger) => -amount,
      (VoucherKind.contra, VoucherSlot.account) => amount,
      _ => 0,
    };

/// Everything [voucher] does to [accountId] (both slots of a transfer when
/// it is From and To at once).
num effectOn(VoucherMoney voucher, String accountId) {
  num total = 0;
  for (final slot in VoucherSlot.values) {
    if (voucher.idIn(slot) == accountId) {
      total += roleEffect(voucher.kind, slot, voucher.amount);
    }
  }
  return total;
}

/// The balance line of the account [accountId] holding [slot]: [before] is
/// its current balance, which already includes the [saved] voucher on edit.
///
/// - after = before + this slot's effect − the saved voucher's effect on
///   this account. With unchanged accounts that is before ± (amount −
///   saved); a newly picked account moves by the full amount; a swapped
///   transfer is covered by the same formula.
/// - From = To (an error state): each row shows its own role's effect.
/// - No amount, or no change (after = before): `after` is null, shown as
///   "Balance RWF 420,000".
///
/// Null for a slot without a balance.
({num before, num? after})? balanceLine({
  required VoucherKind kind,
  required VoucherSlot slot,
  required String accountId,
  required num before,
  required num amount,
  VoucherMoney? saved,
}) {
  if (!slotHasBalance(kind, slot)) return null;
  if (amount <= 0) return (before: before, after: null);
  final after =
      before +
      roleEffect(kind, slot, amount) -
      (saved == null ? 0 : effectOn(saved, accountId));
  return (before: before, after: after == before ? null : after);
}

/// The slot the server checks for an insufficient balance (the voucher's
/// credit side): the payment's Payment mode and the transfer's From; none
/// for receipts.
VoucherSlot? checkedSlot(VoucherKind kind) => switch (kind) {
  VoucherKind.payment => VoucherSlot.account,
  VoucherKind.contra => VoucherSlot.ledger,
  VoucherKind.receipt => null,
};

/// Not enough in [accountName] for [requested]: "Insufficient balance for
/// Cash account. Available: RWF 420,000, Requested: RWF 500,000."
@immutable
class Shortfall {
  const Shortfall({
    required this.accountName,
    required this.available,
    required this.requested,
  });

  final String accountName;
  final num available;
  final num requested;

  @override
  bool operator ==(Object other) =>
      other is Shortfall &&
      other.accountName == accountName &&
      other.available == available &&
      other.requested == requested;

  @override
  int get hashCode => Object.hash(accountName, available, requested);
}

/// The server's rule (VoucherService.validateBalance), so the phone and the
/// server never disagree: on the [checkedSlot] account S,
/// available = balance(S) + (editing and the saved voucher's source was S ?
/// saved amount : 0); short when amount > 0 and available < amount.
///
/// A red "after" elsewhere (a swapped transfer) is information only: the
/// server decides.
Shortfall? shortfallOf({
  required VoucherKind kind,
  required num amount,
  required String? sourceId,
  required String sourceName,
  required num sourceBalance,
  VoucherMoney? saved,
}) {
  final slot = checkedSlot(kind);
  if (slot == null || sourceId == null || amount <= 0) return null;
  final savedBack = saved != null && saved.idIn(slot) == sourceId
      ? saved.amount
      : 0;
  final available = sourceBalance + savedBack;
  if (available >= amount) return null;
  return Shortfall(
    accountName: sourceName,
    available: available,
    requested: amount,
  );
}

/// The server's insufficient-balance answer, matched by its prefix (its
/// figures drop decimals).
bool isInsufficientBalanceMessage(String? message) =>
    (message ?? '').trim().toLowerCase().startsWith('insufficient balance');

/// The server's text with the board's full stop.
String withFullStop(String message) {
  final text = message.trim();
  return text.endsWith('.') ? text : '$text.';
}
