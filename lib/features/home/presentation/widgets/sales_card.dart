import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/widgets/figures.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/features/home/data/home_models.dart';
import 'package:umo_bars_portal/features/home/presentation/sheets/breakdown_sheet.dart';
import 'package:umo_bars_portal/features/home/presentation/sheets/credits_sheet.dart';

/// "Today’s sales", "Yesterday’s sales", otherwise "Sales".
String salesCardTitle(AppLocalizations l10n, Period period) =>
    switch (period.preset) {
      PeriodPreset.today => l10n.homeSalesTitleToday,
      PeriodPreset.yesterday => l10n.homeSalesTitleYesterday,
      _ => l10n.homeSalesTitle,
    };

/// The daily report's four figures under the period's title. Total sales,
/// Paid and Credits open their sheet only when it has lines (then they carry
/// a chevron); Credit payments is always plain text.
class SalesCard extends StatelessWidget {
  const SalesCard({
    super.key,
    required this.report,
    required this.period,
    required this.currency,
  });

  final DailyReport report;

  /// The period [report] covers (titles the card and the sheets).
  final Period period;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = salesCardTitle(l10n, period);
    String money(num value) => formatMoney(value, currency: currency);

    FigureTile figure({
      required int index,
      required IconData icon,
      required Color color,
      required String label,
      required num value,
      VoidCallback? onTap,
    }) {
      final amount = money(value);
      return FigureTile(
        index: index,
        icon: icon,
        iconColor: color,
        label: label,
        value: amount,
        onTap: onTap,
        semanticLabel: onTap == null
            ? l10n.labelValueA11y(label, amount)
            : l10n.homeFigureA11y(label, amount),
      );
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: UmoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
              child: Semantics(
                header: true,
                child: ChangingText(title, style: UmoType.salesCardTitle),
              ),
            ),
            const DashedDivider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
              child: FigureGrid(
                children: [
                  figure(
                    index: 0,
                    icon: Symbols.trending_up_rounded,
                    color: UmoColors.glyphGreen,
                    label: l10n.homeTotalSales,
                    value: report.totalSales,
                    onTap: report.totalSalesHasSheet
                        ? () => showBreakdownSheet(
                            context,
                            title: l10n.homeTotalSales,
                            period: period,
                            total: report.totalSales,
                            lines: report.totalSalesLines,
                          )
                        : null,
                  ),
                  figure(
                    index: 1,
                    icon: Symbols.account_balance_wallet_rounded,
                    color: UmoColors.glyphGreen,
                    label: l10n.homePaid,
                    value: report.paid,
                    onTap: report.paidHasSheet
                        ? () => showBreakdownSheet(
                            context,
                            title: l10n.homePaid,
                            period: period,
                            total: report.paid,
                            lines: report.paidLines,
                          )
                        : null,
                  ),
                  figure(
                    index: 2,
                    icon: Symbols.credit_card_rounded,
                    color: UmoColors.glyphAmber,
                    label: l10n.homeCredits,
                    value: report.credits,
                    onTap: report.creditsHasSheet
                        ? () => showCreditsSheet(
                            context,
                            period: period,
                            total: report.credits,
                            holders: report.creditHolders,
                          )
                        : null,
                  ),
                  figure(
                    index: 3,
                    icon: Symbols.handshake_rounded,
                    color: UmoColors.primary,
                    label: l10n.homeCreditPayments,
                    value: report.creditPayments,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
