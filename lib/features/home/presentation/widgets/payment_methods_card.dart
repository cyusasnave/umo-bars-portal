import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/widgets/figures.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/features/home/data/home_models.dart';
import 'package:umo_bars_portal/features/home/presentation/sheets/breakdown_sheet.dart';
import 'package:umo_bars_portal/features/home/presentation/widgets/home_states.dart';

/// The API sends only the ledger's name, so the glyph is read from it.
IconData paymentModeIcon(String name) {
  final words = name
      .toLowerCase()
      .split(RegExp(r'[^\p{L}\p{N}&]+', unicode: true))
      .where((w) => w.isNotEmpty)
      .toSet();
  bool any(Iterable<String> keys) => keys.any(words.contains);
  if (any(const ['cash', 'espèces', 'especes', 'amafaranga'])) {
    return Symbols.payments_rounded;
  }
  if (any(const ['momo', 'mtn', 'airtel', 'mobile', 'tigo'])) {
    return Symbols.smartphone_rounded;
  }
  if (any(const ['card', 'visa', 'mastercard'])) {
    return Symbols.credit_card_rounded;
  }
  if (any(const ['bank', 'equity', 'bk', 'banque', 'cogebanque'])) {
    return Symbols.account_balance_rounded;
  }
  return Symbols.account_balance_wallet_rounded;
}

/// "Payment methods": one white card with a row per ledger, in API order:
/// the mode's glyph, its name over "{share} of paid", the amount and a
/// chevron that opens its categories sheet. A muted line when no payment
/// came in.
class PaymentMethodsSection extends StatelessWidget {
  const PaymentMethodsSection({
    super.key,
    required this.report,
    required this.period,
    required this.currency,
  });

  final DailyReport report;
  final Period period;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ledgers = report.ledgers;
    String share(LedgerStats ledger) =>
        '${(report.shareOfPaid(ledger) * 100).round()}%';

    final Widget card;
    if (ledgers.isEmpty) {
      card = HomeMutedLine(l10n.homeNoPayments);
    } else {
      card = UmoGroupedCard(
        semanticLabel: l10n.homePaymentMethodsListA11y(
          ledgers.map((l) => '${l.name} ${share(l)}').join(', '),
        ),
        children: [
          for (var i = 0; i < ledgers.length; i++)
            _ModeRow(
              key: ValueKey('${ledgers[i].name}#$i'),
              ledger: ledgers[i],
              share: share(ledgers[i]),
              amount: formatMoney(ledgers[i].amount, currency: currency),
              index: 4 + i,
              first: i == 0,
              onTap: report.ledgerHasSheet(ledgers[i])
                  ? () => showBreakdownSheet(
                      context,
                      title: ledgers[i].name,
                      period: period,
                      total: ledgers[i].amount,
                      lines: report.ledgerLines(ledgers[i]),
                    )
                  : null,
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UmoSpace.titleToCard,
      children: [
        UmoSectionTitle(l10n.homePaymentMethods),
        AnimatedSize(
          duration: UmoMotion.reduced(context)
              ? Duration.zero
              : UmoMotion.expand,
          curve: UmoMotion.ease,
          alignment: Alignment.topCenter,
          child: card,
        ),
      ],
    );
  }
}

class _ModeRow extends StatelessWidget {
  const _ModeRow({
    super.key,
    required this.ledger,
    required this.share,
    required this.amount,
    required this.index,
    required this.first,
    required this.onTap,
  });

  final LedgerStats ledger;
  final String share;
  final String amount;
  final int index;
  final bool first;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shareLine = l10n.homeShareOfPaid(share);
    final large = umoLargeText(context);
    final amountText = ChangingText(
      amount,
      style: UmoType.amount,
      index: index,
      softWrap: false,
    );
    final top = Row(
      spacing: 12,
      children: [
        RowIcon.circle(paymentModeIcon(ledger.name)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(ledger.name, style: UmoType.bodyStrong),
              ChangingText(shareLine, style: UmoType.metaTabular, index: index),
            ],
          ),
        ),
        if (!large) amountText,
        if (onTap != null) const UmoChevron(),
      ],
    );
    final row = ConstrainedBox(
      // The board's separator sits inside the 64 pt row.
      constraints: BoxConstraints(minHeight: first ? 64 : 63),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 8, onTap == null ? 16 : 12, 8),
        // At the largest sizes the amount takes its own line across the row
        // and shrinks rather than being cut.
        child: large
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 2,
                children: [
                  top,
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerEnd,
                      child: amountText,
                    ),
                  ),
                ],
              )
            : top,
      ),
    );
    if (onTap == null) {
      return Semantics(
        container: true,
        label: l10n.labelValueA11y(ledger.name, '$amount, $shareLine'),
        excludeSemantics: true,
        child: row,
      );
    }
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      semanticLabel: l10n.homePaymentMethodRowA11y(ledger.name, amount, share),
      excludeSemantics: true,
      child: row,
    );
  }
}
