import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/reports/shared/data/api_money.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/rep_styles.dart';
import 'package:umo_bars_portal/features/reports/statements/data/trial_balance_data.dart';

const _empty = '–';

/// The trial balance card (Canvas 6 TrialBalance): one row per ledger, then
/// the server's Total row on #2563EB. Rows don't react to taps.
class TrialBalanceCard extends StatelessWidget {
  const TrialBalanceCard({super.key, required this.data});

  final TrialBalanceData data;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final total = data.total;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.repTrialBalance,
      child: UmoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, row) in data.rows.indexed)
              _Row(row: row, divider: i > 0),
            if (total != null) _Row(row: total, total: true),
          ],
        ),
      ),
    );
  }
}

/// ".tbr": padding 12 16, the 17/22 500 name (wrapping) and, 12 pt after
/// it, the Debit and Credit lines (a 48 pt 13/20 #71717A label column and a
/// 124 pt 15/20 right-aligned tabular value column, 8 apart, 2 pt between
/// the lines). A side whose amount is 0 reads "–" in #A1A1AA, except on the
/// Total row, which shows both as sent in white on blue. At the
/// accessibility sizes the lines drop under the name, full width.
class _Row extends StatelessWidget {
  const _Row({required this.row, this.divider = false, this.total = false});

  final TrialBalanceRow row;
  final bool divider;
  final bool total;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = total ? l10n.repTotal : row.ledger;
    final debitEmpty = !total && row.debitEmpty;
    final creditEmpty = !total && row.creditEmpty;
    final debitSpoken = debitEmpty
        ? l10n.repDebitNone
        : l10n.repDebitA11y(spokenApiMoney(l10n, row.debit));
    final creditSpoken = creditEmpty
        ? l10n.repCreditNone
        : l10n.repCreditA11y(spokenApiMoney(l10n, row.credit));

    final nameStyle = total ? RepType.tbTotal : UmoType.bodyStrong;
    final keyStyle = total
        ? RepType.tbKey.copyWith(color: RepColors.onPrimaryMuted)
        : RepType.tbKey;
    final valueStyle = total
        ? RepType.tbAmount.copyWith(
            color: UmoColors.onPrimary,
            fontWeight: FontWeight.w700,
          )
        : RepType.tbAmount;
    final mutedValue = valueStyle.copyWith(color: UmoColors.chevron);

    final large = umoLargeText(context);
    // Both lines share the board's grid: a 48 pt label column and a value
    // column at least 124 pt wide, as wide as the longer amount. At the
    // largest sizes an amount wider than its column scales down rather than
    // being cut; FittedBox reports an unscaled baseline, so those rows centre.
    Widget line(String key, String value, bool empty) => Row(
      crossAxisAlignment: large
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 8,
      children: [
        if (large)
          Text(key, style: keyStyle)
        else
          SizedBox(width: 48, child: Text(key, style: keyStyle)),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            heightFactor: 1,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                empty ? _empty : value,
                maxLines: 1,
                softWrap: false,
                style: empty ? mutedValue : valueStyle,
              ),
            ),
          ),
        ),
      ],
    );

    final lines = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 2,
      children: [
        line(l10n.repDebit, row.debit, debitEmpty),
        line(l10n.repCredit, row.credit, creditEmpty),
      ],
    );
    final grid = large
        ? lines
        : ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48 + 8 + 124),
            child: IntrinsicWidth(child: lines),
          );

    return Semantics(
      label: l10n.repFigureA11y(
        l10n.repFigureA11y(name, debitSpoken),
        creditSpoken,
      ),
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          color: total ? UmoColors.primary : null,
          border: divider
              ? const Border(top: BorderSide(color: UmoColors.hairline))
              : null,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: large
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 6,
                children: [
                  Text(name, style: nameStyle),
                  grid,
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Expanded(child: Text(name, style: nameStyle)),
                  grid,
                ],
              ),
      ),
    );
  }
}

/// The trial balance's first-load skeleton: one card of eight two-line rows
/// under a single "Loading the trial balance" status node.
class TrialBalanceSkeleton extends StatelessWidget {
  const TrialBalanceSkeleton({super.key, required this.label});

  final String label;

  static const _widths = [0.62, 0.48, 0.70, 0.54, 0.40, 0.66, 0.50, 0.58];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: UmoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, w) in _widths.indexed)
                Container(
                  decoration: BoxDecoration(
                    border: i == 0
                        ? null
                        : const Border(
                            top: BorderSide(color: UmoColors.hairline),
                          ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 24,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: FractionallySizedBox(
                            widthFactor: w,
                            child: const Padding(
                              padding: EdgeInsets.only(top: 3),
                              child: Skeleton(height: 16),
                            ),
                          ),
                        ),
                      ),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        spacing: 8,
                        children: [
                          Skeleton(width: 120, height: 13),
                          Skeleton(width: 120, height: 13),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
