import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/features/reports/ledger/data/ledger_data.dart';
import 'package:umo_bars_portal/features/reports/shared/data/api_money.dart';
import 'package:umo_bars_portal/features/reports/shared/data/report_labels.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/rep_styles.dart';

/// A ledger transaction (LedgerTransactions board ".orow", padding 12 16,
/// not tappable), three lines 3 pt apart:
///
/// 1. the description (wrapping; the item, else the voucher type in words,
///    when the server sent none) and the amount, 17/22 600;
/// 2. "Fri 27/11 · RV-38 · Payment received" (15/20 #52525B, wrapping) and
///    the Debit / Credit chip;
/// 3. the item (14/19 #71717A; an empty line when there is none) and
///    "Balance RWF 816,000", the running balance as sent (negative on
///    credit-normal ledgers).
///
/// At the accessibility sizes the amount, the chip and the balance drop
/// under their line. One node for screen readers.
class TransactionRowTile extends StatelessWidget {
  const TransactionRowTile({
    super.key,
    required this.row,
    required this.currency,
    required this.dates,
  });

  final LedgerTransaction row;
  final String currency;
  final UmoDateFormat dates;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final large = umoLargeText(context);
    final type = voucherTypeLabel(l10n, row.voucherType);
    final hasItem = !isNoItemName(row.itemName, row.voucherType);
    final description = row.description ?? (hasItem ? row.itemName! : type);
    final item = hasItem && row.description != null ? row.itemName! : '';
    final date = row.date;
    final meta = [
      if (date != null) dates.day(date),
      ?row.voucherNo,
      if (type.isNotEmpty) type,
    ].join(' · ');
    final side = entrySideLabel(l10n, row.side);
    final debit = isDebitSide(row.side);
    final amount = apiDisplayAmount(row.amount, currency: currency);
    final balance = l10n.repBalanceAmount(
      apiDisplayAmount(row.balance, currency: currency),
    );

    final spokenAmount = spokenApiMoney(l10n, row.amount, currency: currency);
    final label = [
      description,
      if (side.isEmpty)
        spokenAmount
      else if (debit)
        l10n.repDebitA11y(spokenAmount)
      else if (_isCredit(row.side))
        l10n.repCreditA11y(spokenAmount)
      else
        '$side $spokenAmount',
      if (date != null) dates.day(date),
      ?row.voucherNo,
      if (type.isNotEmpty) type,
      if (item.isNotEmpty) item,
      l10n.repBalanceAmount(
        spokenApiMoney(l10n, row.balance, currency: currency),
      ),
    ].join(', ');

    final chip = side.isEmpty
        ? null
        : debit
        ? RepChip.inflow(side)
        : RepChip.outflow(side);

    return Semantics(
      container: true,
      label: label,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 3,
          children: [
            _line(
              large,
              Text(description, style: UmoType.bodyStrong),
              Text(amount, style: UmoType.amount, softWrap: false),
            ),
            _chipLine(large, Text(meta, style: UmoType.metaTabular), chip),
            _line(
              large,
              Text(item, style: RepType.detail),
              Text(balance, style: RepType.detailTrailing, softWrap: false),
            ),
          ],
        ),
      ),
    );
  }

  /// Text and a figure on one baseline 12 pt apart; at the large sizes the
  /// figure goes under the text, scaled down to fit rather than cut.
  Widget _line(bool large, Widget text, Widget figure) {
    if (large) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          text,
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: figure,
          ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 12,
      children: [
        Expanded(child: text),
        figure,
      ],
    );
  }

  Widget _chipLine(bool large, Widget text, Widget? chip) {
    if (chip == null) return text;
    if (large) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [text, chip],
      );
    }
    return Row(
      spacing: 12,
      children: [
        Expanded(child: text),
        chip,
      ],
    );
  }
}

bool _isCredit(String? raw) => (raw ?? '').trim().toUpperCase() == 'CREDIT';
