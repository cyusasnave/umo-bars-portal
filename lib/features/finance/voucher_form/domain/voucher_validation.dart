import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';
import 'package:umo_bars_portal/features/finance/voucher_form/domain/balance_rules.dart';

/// The voucher form's own fields, top to bottom.
enum VoucherField { amount, ledger, account }

/// A particular card's Name ([amount] false) or Amount field.
typedef ParticularField = ({int part, bool amount});

/// Why Save refuses a field (Specs "Validation"; the server checks none of
/// this, critic 12).
sealed class VoucherIssue {
  const VoucherIssue();
}

/// Nothing picked, a blank name, or no digits in an amount.
final class IssueRequired extends VoucherIssue {
  const IssueRequired();
}

/// Digits that make 0.
final class IssueAboveZero extends VoucherIssue {
  const IssueAboveZero();
}

/// A transfer's To is its From.
final class IssueSameAccount extends VoucherIssue {
  const IssueSameAccount();
}

/// The checked account would go below zero (the server's rule).
final class IssueShort extends VoucherIssue {
  const IssueShort(this.shortfall);

  final Shortfall shortfall;
}

/// One particular card as Save checks it.
typedef ParticularCheck = ({int id, String name, num? amount});

/// Every field Save would refuse, in screen order (a particular's name
/// before its amount, cards in order). Per picker: required, then the same
/// account (To only), then the shortfall (board mkPick).
///
/// [amount] is the hero's (received, transfer; null when blank),
/// [particulars] a payment's cards. [ledgerId] / [accountId] are the picks.
Map<Object, VoucherIssue> validateVoucher({
  required VoucherKind kind,
  required num? amount,
  required String? ledgerId,
  required String? accountId,
  List<ParticularCheck> particulars = const [],
  Shortfall? shortfall,
}) {
  final issues = <Object, VoucherIssue>{};
  if (kind.hasAmountHero) {
    if (amount == null) {
      issues[VoucherField.amount] = const IssueRequired();
    } else if (amount <= 0) {
      issues[VoucherField.amount] = const IssueAboveZero();
    }
  }
  final checked = checkedSlot(kind);
  VoucherIssue? slotIssue(VoucherSlot slot, String? id) {
    if (id == null) return const IssueRequired();
    if (slot == VoucherSlot.account && sameAccount(kind, ledgerId, accountId)) {
      return const IssueSameAccount();
    }
    if (slot == checked && shortfall != null) return IssueShort(shortfall);
    return null;
  }

  if (slotIssue(VoucherSlot.ledger, ledgerId) case final issue?) {
    issues[VoucherField.ledger] = issue;
  }
  if (slotIssue(VoucherSlot.account, accountId) case final issue?) {
    issues[VoucherField.account] = issue;
  }
  if (kind.hasParticulars) {
    for (final p in particulars) {
      if (p.name.trim().isEmpty) {
        issues[(part: p.id, amount: false)] = const IssueRequired();
      }
      final a = p.amount;
      if (a == null) {
        issues[(part: p.id, amount: true)] = const IssueRequired();
      } else if (a <= 0) {
        issues[(part: p.id, amount: true)] = const IssueAboveZero();
      }
    }
  }
  return issues;
}

/// A transfer whose From and To are the same account: shown under To as
/// soon as it happens, not only after Save (app-only rule).
bool sameAccount(VoucherKind kind, String? ledgerId, String? accountId) =>
    kind == VoucherKind.contra && ledgerId != null && ledgerId == accountId;
