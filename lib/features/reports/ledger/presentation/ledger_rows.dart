import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/record_row.dart';
import 'package:umo_bars_portal/features/reports/ledger/data/ledger_data.dart';
import 'package:umo_bars_portal/features/reports/shared/data/api_money.dart';

/// A general ledger row (GeneralLedger board ".orow"): the ledger's name
/// (wrapping) and its balance, "Code 015" under it (left out without a
/// code), then "Debits RWF … · Credits RWF …" in 14/19 #71717A, and the
/// chevron. Every amount as the API sent it. Opens the ledger's
/// transactions.
///
/// Read as "Cash, balance RWF 420,000. Transactions", then the code and the
/// debits and credits.
class LedgerRowTile extends StatelessWidget {
  const LedgerRowTile({
    super.key,
    required this.ledger,
    required this.currency,
    required this.onTap,
  });

  final LedgerRow ledger;
  final String currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String shown(Object? value) => apiDisplayAmount(value, currency: currency);
    String spoken(Object? value) =>
        spokenApiMoney(l10n, value, currency: currency);
    final code = ledger.code;
    final codeLine = code == null ? null : l10n.repLedgerCode(code);
    final label = [
      l10n.repLedgerRowA11y(ledger.name, spoken(ledger.balance)),
      ?codeLine,
      l10n.repDebitsCredits(
        spoken(ledger.totalDebits),
        spoken(ledger.totalCredits),
      ),
    ].join(', ');
    return RecordRow(
      title: ledger.name,
      amount: shown(ledger.balance),
      meta: codeLine,
      detail: l10n.repDebitsCredits(
        shown(ledger.totalDebits),
        shown(ledger.totalCredits),
      ),
      semanticLabel: label,
      onTap: onTap,
    );
  }
}
