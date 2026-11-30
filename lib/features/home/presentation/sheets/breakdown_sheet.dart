import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/share_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/home/data/home_models.dart';

/// Body padding of the breakdown and Credits sheets: 0 16, then the 34 pt
/// bottom margin the sheet adds.
const breakdownSheetPadding = EdgeInsets.symmetric(horizontal: 16);

/// The Total sales, Paid and payment-mode sheets: [title], the [period]
/// label, [total], then [lines] in the order given, each with its share bar.
/// A payment mode in credit-category mode passes no lines: period and total
/// only.
///
/// Home calls it with `report.totalSalesLines`, `report.paidLines` or
/// `report.ledgerLines(ledger)` and the shown `HomeState.period`.
Future<void> showBreakdownSheet(
  BuildContext context, {
  required String title,
  required Period period,
  required num total,
  required List<BreakdownLine> lines,
}) => showUmoSheet<void>(
  context,
  title: title,
  padding: breakdownSheetPadding,
  child: _BreakdownBody(period: period, total: total, lines: lines),
);

class _BreakdownBody extends ConsumerWidget {
  const _BreakdownBody({
    required this.period,
    required this.total,
    required this.lines,
  });

  final Period period;
  final num total;
  final List<BreakdownLine> lines;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final currency = ref.watch(currencyCodeProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        SheetTotalHeader(period: period, total: total),
        if (lines.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                for (final line in lines)
                  _ShareLine(
                    name: line.label(l10n.homeCreditPayments),
                    amount: line.amount,
                    fraction: _barFraction(line.amount, total),
                    currency: currency,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The board's `max(2, round(amount × 100 / total))%`. A negative line (credit
/// mode) and a total of 0 or less keep the 2% minimum.
double _barFraction(num amount, num total) {
  if (amount <= 0 || total <= 0) return 0.02;
  return (amount * 100 / total).round().clamp(2, 100) / 100;
}

/// Money as drawn (`−RWF 2,200` in red when negative) and as read ("minus
/// RWF 2,200").
({String text, String spoken, bool negative}) _money(
  BuildContext context,
  num amount,
  String currency,
) {
  final negative = parseAmount(amount).round() < 0;
  final text = formatMoney(amount, currency: currency);
  if (!negative) return (text: text, spoken: text, negative: false);
  final spoken = context.l10n.homeMinusA11y(
    formatMoney(parseAmount(amount).abs(), currency: currency),
  );
  return (text: text, spoken: spoken, negative: true);
}

class _ShareLine extends StatelessWidget {
  const _ShareLine({
    required this.name,
    required this.amount,
    required this.fraction,
    required this.currency,
  });

  final String name;
  final num amount;
  final double fraction;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final money = _money(context, amount, currency);
    return Semantics(
      container: true,
      label: '$name, ${money.spoken}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          SheetAmountLine(
            text: name,
            amount: money.text,
            style: UmoType.body,
            amountStyle: money.negative
                ? UmoType.amount.copyWith(color: UmoColors.danger)
                : UmoType.amount,
          ),
          ShareBar(fraction),
        ],
      ),
    );
  }
}

/// The header block of the breakdown and Credits sheets (padding 0 4, gap 2):
/// the period label in 15/20 #52525B ("Today · Sat 28/11", or just
/// "3/11 – 9/11" for a custom range), then the 28/34 total.
class SheetTotalHeader extends ConsumerWidget {
  const SheetTotalHeader({
    super.key,
    required this.period,
    required this.total,
  });

  final Period period;
  final num total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final year = ref.watch(businessDateProvider)?.year ?? DateTime.now().year;
    final f = UmoDateFormat(context.l10n, currentYear: year);
    final money = _money(context, total, ref.watch(currencyCodeProvider));
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            Text(period.label(f), style: UmoType.metaTabular),
            Semantics(
              label: money.spoken,
              excludeSemantics: true,
              // Shrinks rather than breaking the figure at the largest sizes.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  money.text,
                  softWrap: false,
                  style: money.negative
                      ? UmoType.breakdownTotal.copyWith(color: UmoColors.danger)
                      : UmoType.breakdownTotal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A name on the left that wraps and an amount on the right that never does
/// (gap 12). At the accessibility text sizes the amount moves under the name
/// instead of squeezing it, and shrinks if it is still wider than the line.
class SheetAmountLine extends StatelessWidget {
  const SheetAmountLine({
    super.key,
    required this.text,
    required this.amount,
    required this.style,
    required this.amountStyle,
  });

  final String text;
  final String amount;
  final TextStyle style;
  final TextStyle amountStyle;

  @override
  Widget build(BuildContext context) {
    final name = Text(text, style: style);
    final value = Text(amount, style: amountStyle, softWrap: false);
    if (umoLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 2,
        children: [
          name,
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: value,
            ),
          ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Expanded(child: name),
        value,
      ],
    );
  }
}
