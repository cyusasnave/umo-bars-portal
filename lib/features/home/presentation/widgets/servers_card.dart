import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/initials.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/avatar.dart';
import 'package:umo_bars_portal/core/widgets/expandable_row.dart';
import 'package:umo_bars_portal/core/widgets/figures.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/features/home/data/home_models.dart';
import 'package:umo_bars_portal/features/home/presentation/widgets/home_states.dart';

/// "Servers": a row per server in API order, each opening in place (one at
/// a time). By-items mode: paid, "Credits {amount}", then the categories
/// and Credit payments. Credit-category mode: what the server hands in,
/// "Sales {amount}", then Sales, − Credits, + Credit payments and Paid.
class ServersSection extends StatefulWidget {
  const ServersSection({
    super.key,
    required this.report,
    required this.currency,
  });

  final DailyReport report;
  final String currency;

  @override
  State<ServersSection> createState() => _ServersSectionState();
}

class _ServersSectionState extends State<ServersSection> {
  /// The open row's key; opening another closes it.
  String? _open;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = widget.report.serverRows;
    // Server figures fade after the sales card's and Payment methods'.
    final firstIndex = 4 + widget.report.ledgers.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UmoSpace.titleToCard,
      children: [
        UmoSectionTitle(l10n.homeServers),
        AnimatedSize(
          duration: UmoMotion.reduced(context)
              ? Duration.zero
              : UmoMotion.expand,
          curve: UmoMotion.ease,
          alignment: Alignment.topCenter,
          child: rows.isEmpty
              ? HomeMutedLine(l10n.homeNoSalesRecorded)
              : UmoCard(
                  child: DividedRows(
                    children: [
                      for (var i = 0; i < rows.length; i++)
                        _serverRow(
                          context,
                          rows[i],
                          '${rows[i].name}#$i',
                          firstIndex + i,
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _serverRow(
    BuildContext context,
    ServerRow row,
    String key,
    int index,
  ) {
    final l10n = context.l10n;
    final large = umoLargeText(context);
    String money(num value) => formatMoney(value, currency: widget.currency);
    final amount = money(row.amount);
    final meta = row.creditMode
        ? l10n.homeServerSales(money(row.sales))
        : l10n.homeServerCredits(money(row.credits));
    final negative = row.creditMode && row.amountIsNegative;
    final amountA11y = negative
        ? l10n.homeMinusA11y(money(row.amount.abs()))
        : amount;
    return ExpandableRow(
      key: ValueKey(key),
      expanded: _open == key,
      onToggle: () => setState(() => _open = _open == key ? null : key),
      semanticLabel: [row.name, amountA11y, meta].join(', '),
      // At the largest sizes the name and the lines get the row's width.
      leading: large ? null : InitialsAvatar(initials: initialsOf(row.name)),
      detailsPadding: large
          ? const EdgeInsets.fromLTRB(16, 0, 12, 12)
          : const EdgeInsets.fromLTRB(64, 0, 44, 12),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 2,
        children: [
          _ServerHeadline(
            name: row.name,
            amount: amount,
            negative: negative,
            index: index,
          ),
          _ServerMeta(
            label: row.creditMode ? l10n.homeServerSalesLine : l10n.homeCredits,
            amount: money(row.creditMode ? row.sales : row.credits),
            index: index,
          ),
        ],
      ),
      details: row.creditMode
          ? _creditModeLines(context, row, money, index)
          : [
              for (final line in row.lines)
                _ServerLine(
                  name: line.label(l10n.homeCreditPayments),
                  amount: money(line.amount),
                  index: index,
                ),
            ],
    );
  }

  List<Widget> _creditModeLines(
    BuildContext context,
    ServerRow row,
    String Function(num) money,
    int index,
  ) {
    final l10n = context.l10n;
    final credits = money(row.credits.abs());
    final loans = money(row.loans.abs());
    return [
      _ServerLine(
        name: l10n.homeServerSalesLine,
        amount: money(row.sales),
        index: index,
      ),
      _ServerLine(
        name: l10n.homeCredits,
        amount: formatSignedMoney(
          row.credits,
          MoneySign.minus,
          currency: widget.currency,
        ),
        amountA11y: l10n.homeMinusA11y(credits),
        index: index,
      ),
      _ServerLine(
        name: l10n.homeCreditPayments,
        amount: row.loansIsZero
            ? '—'
            : formatSignedMoney(
                row.loans,
                MoneySign.plus,
                currency: widget.currency,
              ),
        amountA11y: row.loansIsZero
            ? l10n.homeNoneA11y
            : l10n.homePlusA11y(loans),
        index: index,
      ),
      _ServerLine(
        name: l10n.homePaid,
        amount: money(row.amount),
        amountA11y: row.amountIsNegative
            ? l10n.homeMinusA11y(money(row.amount.abs()))
            : null,
        strong: true,
        negative: row.amountIsNegative,
        index: index,
      ),
    ];
  }
}

/// Never cut: at the largest text sizes a full amount shrinks to fit its
/// line instead.
Widget _fitted(Widget amount) => Align(
  alignment: AlignmentDirectional.centerEnd,
  child: FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerEnd,
    child: amount,
  ),
);

/// "Sales RWF 536,000" (15/20 #52525B). The amount is one unit that never
/// breaks: the line wraps between the label and the amount, and an amount
/// wider than the row on its own shrinks to fit.
class _ServerMeta extends StatelessWidget {
  const _ServerMeta({
    required this.label,
    required this.amount,
    required this.index,
  });

  final String label;
  final String amount;
  final int index;

  @override
  Widget build(BuildContext context) {
    final style = UmoType.metaTabular;
    final space = TextPainter(
      text: TextSpan(text: ' ', style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final gap = space.width;
    space.dispose();
    return Wrap(
      spacing: gap,
      children: [
        Text(label, style: style),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: ChangingText(
            amount,
            style: style,
            index: index,
            softWrap: false,
          ),
        ),
      ],
    );
  }
}

/// The server's name (17/22 600) and amount (red when a credit-mode server
/// owes). At the largest text sizes the amount goes under the name.
class _ServerHeadline extends StatelessWidget {
  const _ServerHeadline({
    required this.name,
    required this.amount,
    required this.negative,
    required this.index,
  });

  final String name;
  final String amount;
  final bool negative;
  final int index;

  @override
  Widget build(BuildContext context) {
    final n = Text(name, style: UmoType.bodyStrong);
    final a = ChangingText(
      amount,
      style: negative
          ? UmoType.amount.copyWith(color: UmoColors.danger)
          : UmoType.amount,
      index: index,
      softWrap: false,
    );
    if (umoLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 2,
        children: [n, _fitted(a)],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 8,
      children: [
        Expanded(child: n),
        a,
      ],
    );
  }
}

/// One line under an open server: name left, amount right (15/20 #52525B;
/// the credit-mode Paid line 600 #09090B, red when negative). At the
/// largest text sizes the amount goes under the name.
class _ServerLine extends StatelessWidget {
  const _ServerLine({
    required this.name,
    required this.amount,
    this.amountA11y,
    this.strong = false,
    this.negative = false,
    required this.index,
  });

  final String name;
  final String amount;
  final String? amountA11y;
  final bool strong;
  final bool negative;
  final int index;

  @override
  Widget build(BuildContext context) {
    final style = UmoType.metaTabular.copyWith(
      color: negative
          ? UmoColors.danger
          : (strong ? UmoColors.text : UmoColors.textSecondary),
      fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
    );
    final n = Text(name, style: style);
    final a = ChangingText(amount, style: style, index: index, softWrap: false);
    return Semantics(
      container: true,
      label: context.l10n.labelValueA11y(name, amountA11y ?? amount),
      excludeSemantics: true,
      child: umoLargeText(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [n, _fitted(a)],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(child: n),
                a,
              ],
            ),
    );
  }
}
