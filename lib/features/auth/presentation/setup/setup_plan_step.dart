import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/data/auth_models.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_controller.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_style.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/guidance_line.dart';

/// Step 4 of 5: plans priced for the number of businesses added.
List<Widget> setupPlanStep(
  BuildContext context, {
  required SetupState state,
  required SetupController ctrl,
}) {
  final l10n = context.l10n;
  final plans = state.plans;
  return [
    AuthIntro(title: l10n.setupChoosePlan, subtitle: l10n.setupPlanSubtitle),
    _PricedForCard(state: state, onEdit: ctrl.toList),
    if (state.plansFailure != null)
      _LoadError(failure: state.plansFailure!, onRetry: ctrl.retryPlans)
    else if (plans == null)
      ...List.generate(3, (_) => const _PlanSkeleton())
    else if (plans.isEmpty)
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          l10n.setupNoPlans,
          style: setupText(15, 20, color: AuthColors.textSecondary),
        ),
      )
    else
      Semantics(
        container: true,
        label: l10n.setupPlansA11y,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            for (final plan in plans)
              _PlanCard(
                plan: plan,
                quantity: state.quantity,
                balance: state.balances[plan.id],
                balanceFailed: state.balanceFailures.contains(plan.id),
                selected: plan.id == state.planId,
                onTap: () => ctrl.selectPlan(plan.id),
                onRetry: () => ctrl.retryBalance(plan.id),
              ),
          ],
        ),
      ),
  ];
}

class _PricedForCard extends StatelessWidget {
  const _PricedForCard({required this.state, required this.onEdit});

  final SetupState state;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final names = state.businesses.map((b) => b.data.name.trim()).join(', ');
    return SetupCard(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        spacing: 12,
        children: [
          const Icon(
            Symbols.storefront_rounded,
            size: 24,
            color: AuthColors.textSecondary,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    l10n.setupPricedFor(state.quantity),
                    style: setupText(
                      17,
                      22,
                      weight: FontWeight.w600,
                      tabular: true,
                    ),
                  ),
                  if (names.isNotEmpty)
                    Text(
                      names,
                      style: setupText(15, 20, color: AuthColors.textSecondary),
                    ),
                ],
              ),
            ),
          ),
          AuthTextButton(
            label: l10n.setupEdit,
            semanticLabel: l10n.setupEditBusinessesA11y,
            onPressed: onEdit,
            fontSize: 17,
            fontWeight: FontWeight.w600,
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.quantity,
    required this.balance,
    required this.balanceFailed,
    required this.selected,
    required this.onTap,
    required this.onRetry,
  });

  final Plan plan;
  final int quantity;
  final PlanBalance? balance;
  final bool balanceFailed;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final total = balance?.totalAmount;
    final description = plan.description?.trim();
    final price = total == null ? null : setupPriceLine(l10n, plan, total);
    final each = quantity > 1
        ? l10n.setupPerBusiness(
            setupMoney(setupUnitPrice(plan, quantity), plan),
            quantity,
          )
        : null;

    final Widget priceBlock;
    if (price != null) {
      priceBlock = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Text(
            price,
            style: setupText(20, 25, weight: FontWeight.w700, tabular: true),
          ),
          if (each != null)
            Text(
              each,
              style: setupText(
                13,
                18,
                color: AuthColors.textSecondary,
                tabular: true,
              ),
            ),
        ],
      );
    } else if (balanceFailed) {
      priceBlock = Row(
        children: [
          Flexible(child: SetupHelp(l10n.setupPriceFailed, error: true)),
          AuthTextButton(
            label: l10n.tryAgain,
            onPressed: onRetry,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ],
      );
    } else {
      priceBlock = const Padding(
        padding: EdgeInsets.symmetric(vertical: 2),
        child: Skeleton(width: 168, height: 21),
      );
    }

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: Pressable(
        onTap: onTap,
        haptic: UmoHaptic.selection,
        button: false,
        child: AnimatedContainer(
          duration: UmoMotion.select,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected ? AuthColors.selectedRow : Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AuthColors.primary : SetupColors.ring,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          plan.name,
                          style: setupText(17, 22, weight: FontWeight.w600),
                        ),
                        priceBlock,
                      ],
                    ),
                  ),
                  Icon(
                    selected
                        ? Symbols.check_circle_rounded
                        : Symbols.radio_button_unchecked_rounded,
                    fill: selected ? 1 : 0,
                    size: 24,
                    color: selected ? AuthColors.primary : SetupColors.ring,
                  ),
                ],
              ),
              if (description != null && description.isNotEmpty)
                Text(
                  description,
                  style: setupText(15, 20, color: AuthColors.textSecondary),
                ),
              if (plan.hasTrial)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 24),
                    padding: const EdgeInsets.fromLTRB(4, 2, 8, 2),
                    decoration: BoxDecoration(
                      color: SetupColors.trialFill,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      children: [
                        const Icon(
                          Symbols.redeem_rounded,
                          size: 16,
                          color: AuthColors.ruleMet,
                        ),
                        Flexible(
                          child: Text(
                            l10n.setupTrialBadge(plan.trialPeriodDays),
                            style: setupText(
                              13,
                              18,
                              weight: FontWeight.w600,
                              color: AuthColors.ruleMet,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanSkeleton extends StatelessWidget {
  const _PlanSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Skeleton(width: 96, height: 18),
            Skeleton(width: 176, height: 22),
            Skeleton(height: 16),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.failure, required this.onRetry});

  final AuthFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final offline = failure.isNetwork;
    return SetupCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(
            offline ? l10n.noConnectionTitle : l10n.errorTitle,
            style: setupText(17, 22, weight: FontWeight.w600),
          ),
          Text(
            offline
                ? l10n.setupOfflineBody
                : (failure.message ?? l10n.errorBody),
            style: setupText(15, 20, color: AuthColors.textSecondary),
          ),
          AuthTextButton(
            label: l10n.tryAgain,
            onPressed: onRetry,
            fontSize: 17,
            fontWeight: FontWeight.w600,
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}

/// Step 5 of 5: the summary, then the trial timeline or the IremboPay note.
List<Widget> setupReviewStep(
  BuildContext context, {
  required SetupState state,
  required SetupController ctrl,
}) {
  final l10n = context.l10n;
  final plan = state.selectedPlan;
  final balance = state.selectedBalance;
  final trial = state.trialSelected;

  final intro = AuthIntro(
    title: trial ? l10n.setupReviewTrialTitle : l10n.setupReviewPayTitle,
    subtitle: l10n.setupReviewSubtitle,
  );
  if (state.plansFailure != null) {
    return [
      intro,
      _LoadError(failure: state.plansFailure!, onRetry: ctrl.retryPlans),
    ];
  }
  if (plan == null || balance == null) {
    return [
      intro,
      if (plan != null && state.balanceFailures.contains(plan.id))
        _LoadError(
          failure: const OtherFailure(),
          onRetry: () => ctrl.retryBalance(plan.id),
        )
      else
        const _PlanSkeleton(),
    ];
  }

  final total = setupMoney(balance.totalAmount, plan);
  final price = setupPriceLine(l10n, plan, balance.totalAmount);
  final row = setupText(15, 20);
  final secondary = row.copyWith(color: AuthColors.textSecondary);
  const divider = BorderSide(color: SetupColors.hairline);
  final count = Text(
    l10n.setupReviewBusinessCount(state.quantity),
    style: secondary.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );
  final names = Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: 4,
    children: [
      for (final b in state.businesses)
        Text(
          b.data.name.trim(),
          textAlign: TextAlign.end,
          style: row.copyWith(fontWeight: FontWeight.w600),
        ),
    ],
  );

  return [
    intro,
    if (state.paymentNotConfirmed)
      AuthBanner(
        icon: Symbols.info_rounded,
        tone: AuthBannerTone.warning,
        lead: l10n.setupPaymentNotConfirmedLead,
        body: l10n.setupPaymentNotConfirmedBody,
      ),
    SetupCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(border: Border(bottom: divider)),
            child: AuthType.largeText(context)
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 4,
                    children: [count, names],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      count,
                      Expanded(child: names),
                    ],
                  ),
          ),
          _SummaryRow(
            border: true,
            label: Text(l10n.setupReviewPlan, style: secondary),
            value: Text(
              plan.name,
              textAlign: TextAlign.end,
              style: row.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          _SummaryRow(
            label: Text(
              trial ? l10n.setupDueToday : l10n.setupTotalToday,
              style: row.copyWith(fontWeight: FontWeight.w600),
            ),
            value: Text(
              trial ? setupMoney(0, plan) : total,
              textAlign: TextAlign.end,
              style: setupText(17, 22, weight: FontWeight.w700, tabular: true),
            ),
          ),
        ],
      ),
    ),
    if (trial)
      _Timeline(
        trialEnd: setupTrialEnd(context, plan),
        price: state.quantity > 1
            ? l10n.setupTimelineAfterPriceMany(price, state.quantity)
            : price,
      )
    else
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            const Icon(
              Symbols.lock_rounded,
              size: 20,
              color: AuthColors.textSecondary,
            ),
            Expanded(child: Text(l10n.setupIremboNote, style: secondary)),
          ],
        ),
      ),
  ];
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.border = false,
  });

  final Widget label;
  final Widget value;
  final bool border;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: border
          ? const BoxDecoration(
              border: Border(bottom: BorderSide(color: SetupColors.hairline)),
            )
          : null,
      // At the largest sizes the label alone can fill the row; stack them.
      child: AuthType.largeText(context)
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [label, value],
            )
          : Row(
              spacing: 12,
              children: [
                label,
                Expanded(child: value),
              ],
            ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.trialEnd, required this.price});

  final String trialEnd;
  final String price;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final base = setupText(15, 20);
    const bold = TextStyle(fontWeight: FontWeight.w600);

    Widget item(
      IconData icon,
      Color color,
      List<InlineSpan> spans, {
      bool filled = false,
    }) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        SizedBox(
          width: 24,
          height: 20,
          child: Icon(icon, size: 20, fill: filled ? 1 : 0, color: color),
        ),
        Expanded(
          child: Text.rich(TextSpan(children: spans), style: base),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.all(4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.setupWhatNext,
              style: setupText(15, 20, weight: FontWeight.w600),
            ),
          ),
          item(Symbols.play_circle_rounded, AuthColors.ruleMet, filled: true, [
            TextSpan(text: l10n.setupTimelineToday, style: bold),
            TextSpan(text: l10n.setupTimelineTodayRest),
          ]),
          item(Symbols.event_rounded, AuthColors.textSecondary, [
            TextSpan(text: trialEnd, style: bold),
            TextSpan(text: l10n.setupTimelineTrialEndRest),
          ]),
          item(Symbols.payments_rounded, AuthColors.textSecondary, [
            TextSpan(text: l10n.setupTimelineAfterLead),
            TextSpan(
              text: price,
              style: bold.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            TextSpan(text: l10n.setupTimelineAfterRest),
          ]),
        ],
      ),
    );
  }
}
