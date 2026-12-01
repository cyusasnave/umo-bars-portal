import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/features/orders/data/orders_models.dart';

/// The same person written twice (trimmed, case-insensitive), e.g. a credit
/// bill "paid by" its own client (portal sameName). False when either is
/// missing.
bool sameName(String? a, String? b) =>
    a != null &&
    b != null &&
    a.trim().isNotEmpty &&
    a.trim().toLowerCase() == b.trim().toLowerCase();

/// What a paid bill brought in (portal settlementOf, ported as is): the Paid
/// row's amount, the details sheet's payment card and the bills export.
@immutable
class Settlement {
  const Settlement({
    required this.total,
    required this.declared,
    required this.isCredit,
    required this.isSplit,
    required this.received,
    required this.outstanding,
    required this.tip,
    required this.loan,
    required this.loanClaims,
    required this.methods,
    required this.payers,
    required this.handedOver,
  });

  /// The bill (`totalAmount`).
  final num total;

  /// `settledOn` was sent.
  final bool declared;
  final bool isCredit;

  /// More than one payment part.
  final bool isSplit;

  /// Paid on the bill: the bill, or a credit bill's paid amount within
  /// 0 … bill; 0 until declared.
  final num received;

  /// What a declared credit bill leaves on credit (On credit −).
  final num outstanding;

  /// 0 until declared.
  final num tip;

  /// Σ loan claim amounts; 0 until declared.
  final num loan;
  final List<LoanClaim> loanClaims;

  /// Each distinct payment mode in the order used: the split parts' ledgers,
  /// else the bill's one ledger. Empty before a mode is set.
  final List<String> methods;

  /// Distinct payers, without the bill's own client.
  final List<String> payers;

  /// received + tip + loan once declared, else the bill.
  final num handedOver;

  /// The portal's breakdown shows only for a declared bill that is split or
  /// has a tip, a loan payment or something on credit.
  bool get hasBreakdown =>
      declared && (isSplit || tip > 0 || loan > 0 || outstanding > 0);
}

Settlement settlementOf(SaleDraft draft) {
  final total = draft.totalAmount;
  final declared = draft.isDeclared;
  final isCredit = draft.isCredit;
  final rawPaid = isCredit ? draft.paidAmount : total;
  final received = declared ? math.min(math.max(rawPaid, 0), total) : 0;
  final outstanding = declared && isCredit ? math.max(total - received, 0) : 0;
  final tip = declared ? draft.tipAmount : 0;
  final loan = declared
      ? draft.loanClaims.fold<num>(0, (sum, claim) => sum + claim.amount)
      : 0;
  final isSplit = draft.payments.length > 1;
  final methods = isSplit
      ? draft.payments.map((p) => p.accountName).whereType<String>()
      : [?draft.accountName];
  final payers =
      (isSplit ? draft.payments.map((p) => p.payerName) : [draft.payerName])
          .whereType<String>()
          .where((name) => !sameName(name, draft.clientName));
  return Settlement(
    total: total,
    declared: declared,
    isCredit: isCredit,
    isSplit: isSplit,
    received: received,
    outstanding: outstanding,
    tip: tip,
    loan: loan,
    loanClaims: draft.loanClaims,
    methods: methods.toSet().toList(growable: false),
    payers: payers.toSet().toList(growable: false),
    handedOver: declared ? received + tip + loan : total,
  );
}
