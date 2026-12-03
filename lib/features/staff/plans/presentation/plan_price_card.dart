import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/staff/plans/application/plan_format.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_text.dart';

/// The details' price card (padding 16, gap 2): the currency code 20/600
/// #52525B, a space and the base price 34/41 700 −0.02 em tabular, in the
/// plan's own currency; under it '{cycle} · Setup fee {currency} {fee}' or
/// '{cycle} · No setup fee' (15/20 #52525B). The amount drops under the code
/// rather than shrink, and never breaks between digits. One node: "RWF 30,000, Monthly · Setup fee …".
class PlanPriceCard extends StatelessWidget {
  const PlanPriceCard({super.key, required this.plan});

  final StaffPlan plan;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cycle = enumLabel(plan.billingCycle);
    final fee = plan.setupFee > 0
        ? planMoney(plan.currency, plan.setupFee)
        : null;
    final String line;
    if (cycle.isEmpty) {
      line = fee == null
          ? l10n.staffPlanNoSetupFee
          : l10n.staffPlanSetupFeeLine(fee);
    } else {
      line = fee == null
          ? l10n.staffPlanCycleNoSetupFee(cycle)
          : l10n.staffPlanCycleSetupFee(cycle, fee);
    }
    final hero = UmoType.heroAmount.copyWith(letterSpacing: -0.02 * 34);
    return Semantics(
      container: true,
      label: '${planMoney(plan.currency, plan.basePrice)}, $line',
      excludeSemantics: true,
      child: UmoCard(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              _HeroPrice(
                currency: plan.currency,
                amount: planAmount(plan.basePrice),
                style: hero,
              ),
              Text(line, style: UmoType.meta),
            ],
          ),
        ),
      ),
    );
  }
}

/// The code and the amount on one baseline when both fit; else the amount
/// on its own line, scaled down only when it alone is wider than the card.
class _HeroPrice extends StatelessWidget {
  const _HeroPrice({
    required this.currency,
    required this.amount,
    required this.style,
  });

  final String currency;
  final String amount;
  final TextStyle style;

  static const _gap = 6.0;

  @override
  Widget build(BuildContext context) {
    final codeStyle = style.copyWith(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      color: UmoColors.textSecondary,
    );
    final code = Text(currency, style: codeStyle);
    final figure = Text(amount, softWrap: false, maxLines: 1, style: style);
    return LayoutBuilder(
      builder: (context, constraints) {
        double width(String text, TextStyle style) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: style),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 1,
          )..layout();
          final w = painter.width;
          painter.dispose();
          return w;
        }

        final fits =
            currency.isEmpty ||
            width(currency, codeStyle) + _gap + width(amount, style) <=
                constraints.maxWidth;
        if (fits) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: _gap,
            children: [
              if (currency.isNotEmpty) code,
              Flexible(child: figure),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            code,
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: figure,
            ),
          ],
        );
      },
    );
  }
}

/// The price card while the plan loads: a 34 pt and a 15 pt line.
class PlanPriceCardSkeleton extends StatelessWidget {
  const PlanPriceCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const UmoCard(
      padding: EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Skeleton(width: 180, height: 34),
            Skeleton(width: 150, height: 15),
          ],
        ),
      ),
    );
  }
}
