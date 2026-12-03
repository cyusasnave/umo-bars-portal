import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/features/staff/plans/application/plan_format.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_text.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/status_tones.dart';

const _tabular = [FontFeature.tabularFigures()];

/// One Canvas 8 ".orow" (plan rows, features, tiers, add-ons): padding
/// 12 10 12 16, lines 3 pt apart.
///
/// - Line 1: [title] 17/22 500 (wraps; tabular with [titleTabular]) and
///   [trailing] on its baseline 12 pt after it: a price (17/22 600 tabular,
///   never wrapping) or, with [trailingWraps], free text (500) that takes up
///   to 45% of the line, right-aligned and wrapping.
/// - [meta] 15/20 #52525B (tabular with [metaTabular]), wrapping.
/// - [chips] wrap 6 pt apart, 2 pt lower.
/// - With [onTap]: one button with the chevron centred and the #F4F4F5
///   pressed fill; otherwise one text node. Both read [semanticLabel].
///
/// At the accessibility sizes a price drops under the title (scaled down to
/// fit, never cut) and wrapping text stacks under it.
class PlanLine extends StatelessWidget {
  const PlanLine({
    super.key,
    required this.title,
    required this.semanticLabel,
    this.titleTabular = false,
    this.trailing,
    this.trailingWraps = false,
    this.meta,
    this.metaTabular = false,
    this.chips = const [],
    this.onTap,
  });

  final String title;
  final String semanticLabel;
  final bool titleTabular;
  final String? trailing;
  final bool trailingWraps;
  final String? meta;
  final bool metaTabular;
  final List<Widget> chips;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final large = umoLargeText(context);
    final titleText = Text(
      title,
      style: titleTabular
          ? UmoType.bodyStrong.copyWith(fontFeatures: _tabular)
          : UmoType.bodyStrong,
    );
    final trailing = this.trailing;
    final Widget line1;
    if (trailing == null) {
      line1 = titleText;
    } else if (trailingWraps) {
      final value = UmoType.amount.copyWith(fontWeight: FontWeight.w500);
      line1 = large
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                titleText,
                Text(trailing, style: value),
              ],
            )
          : LayoutBuilder(
              builder: (context, constraints) => Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                spacing: 12,
                children: [
                  Expanded(child: titleText),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth * 0.45,
                    ),
                    child: Text(
                      trailing,
                      style: value,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            );
    } else {
      final amount = Text(trailing, style: UmoType.amount, softWrap: false);
      line1 = large
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                titleText,
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: amount,
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: 12,
              children: [
                Expanded(child: titleText),
                amount,
              ],
            );
    }

    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        line1,
        if (meta case final meta?)
          Text(meta, style: metaTabular ? UmoType.metaTabular : UmoType.meta),
        if (chips.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Wrap(spacing: 6, runSpacing: 6, children: chips),
          ),
      ],
    );

    final row = Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
      child: Row(
        spacing: 10,
        children: [
          Expanded(child: texts),
          if (onTap != null) const UmoChevron(),
        ],
      ),
    );

    if (onTap == null) {
      return Semantics(
        container: true,
        label: semanticLabel,
        excludeSemantics: true,
        child: SizedBox(width: double.infinity, child: row),
      );
    }
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      child: row,
    );
  }
}

/// A plan's status chip: the lookup name formatted, ACTIVE green, INACTIVE
/// amber, ARCHIVED and anything else muted. Null without a status.
StatusChip? planStatusChip(String? status) {
  final label = enumLabel(status);
  if (label.isEmpty) return null;
  return StatusChip(label: label, tone: planStatusTone(status));
}

ChipTone planStatusTone(String? status) => switch (staffStatusTone(status)) {
  ChipTone.success => ChipTone.success,
  ChipTone.caution => ChipTone.caution,
  _ => ChipTone.muted,
};

/// A plan in the Plans card: name and price, '{type} · {cycle}', the
/// status and trial chips, the chevron. Read as "{name}, {type}, {cycle},
/// {price}, {status}, {trial}".
///
/// With [leaving] the row fades and its height closes in 250 ms (ease-in),
/// then [onLeft] runs; Reduce Motion skips the animation.
class PlanRow extends StatefulWidget {
  const PlanRow({
    super.key,
    required this.plan,
    required this.onTap,
    this.leaving = false,
    this.onLeft,
  });

  final StaffPlan plan;
  final VoidCallback onTap;
  final bool leaving;
  final VoidCallback? onLeft;

  @override
  State<PlanRow> createState() => _PlanRowState();
}

class _PlanRowState extends State<PlanRow> with SingleTickerProviderStateMixin {
  late final AnimationController _leave = AnimationController(
    vsync: this,
    duration: UmoMotion.close,
    value: 1,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _leave,
    curve: UmoMotion.easeIn.flipped,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeLeave();
  }

  @override
  void didUpdateWidget(PlanRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeLeave();
  }

  void _maybeLeave() {
    if (!widget.leaving || _started) return;
    _started = true;
    if (UmoMotion.reduced(context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _left());
      return;
    }
    _leave.reverse().whenComplete(_left);
  }

  void _left() {
    if (mounted) widget.onLeft?.call();
  }

  @override
  void dispose() {
    _leave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final plan = widget.plan;
    final price = planMoney(plan.currency, plan.basePrice);
    final type = enumLabel(plan.planType);
    final cycle = enumLabel(plan.billingCycle);
    final status = planStatusChip(plan.status);
    final trial = planTrialLabel(l10n, plan);
    final label = type.isNotEmpty && cycle.isNotEmpty && status != null
        ? l10n.staffPlanRowA11y(
            plan.name,
            type,
            cycle,
            price,
            status.label,
            trial,
          )
        : [
            plan.name,
            type,
            cycle,
            price,
            ?status?.label,
            trial,
          ].where((t) => t.isNotEmpty).join(', ');

    Widget row = PlanLine(
      title: plan.name,
      trailing: price,
      meta: planTypeCycle(l10n, plan),
      chips: [
        ?status,
        StatusChip(
          label: trial,
          tone: plan.trialPeriodDays > 0 ? ChipTone.info : ChipTone.muted,
        ),
      ],
      semanticLabel: label,
      onTap: widget.onTap,
    );
    if (widget.leaving) {
      row = IgnorePointer(
        child: ExcludeSemantics(
          child: FadeTransition(
            opacity: _curve,
            child: SizeTransition(
              sizeFactor: _curve,
              alignment: Alignment.topCenter,
              child: row,
            ),
          ),
        ),
      );
    }
    return row;
  }
}
