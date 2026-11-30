import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_wheels.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';

/// The white card holding the date rows and their wheels (".rcard"): radius
/// 16 with a 1 pt #E4E4E7 inset ring, or a 1.5 pt blue ring while the applied
/// period is this card's custom one ([applied]).
class RangeCard extends StatelessWidget {
  const RangeCard({super.key, required this.children, this.applied = false});

  final List<Widget> children;
  final bool applied;

  static const _radius = BorderRadius.all(Radius.circular(UmoRadius.rangeCard));

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: UmoMotion.select,
      curve: UmoMotion.ease,
      decoration: const BoxDecoration(
        color: UmoColors.surface,
        borderRadius: _radius,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: _radius,
        border: Border.all(
          color: applied ? UmoColors.primary : UmoColors.hairline,
          width: applied ? 1.5 : 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: _radius,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

/// A 52 pt row with its date in a pill (".rrow" + ".dpill"): label 17/22,
/// pill 34 pt, radius 8, #F4F4F5, 17 pt tabular, blue while its wheel is
/// [open]. [divider] draws the 1 pt line above (the To row).
class DatePillRow extends StatelessWidget {
  const DatePillRow({
    super.key,
    required this.label,
    required this.value,
    required this.open,
    required this.onTap,
    this.divider = false,
  });

  final String label;
  final String value;
  final bool open;
  final VoidCallback onTap;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      haptic: UmoHaptic.selection,
      expanded: open,
      semanticLabel: context.l10n.labelValueA11y(label, value),
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: divider
              ? const Border(top: BorderSide(color: UmoColors.hairline))
              : null,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 12, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 12,
              children: [
                Flexible(child: Text(label, style: UmoType.body)),
                Flexible(
                  // 22 pt text + 6 + 6 = the 34 pt pill; grows with the text.
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: const BoxDecoration(
                      color: UmoColors.tile,
                      borderRadius: BorderRadius.all(
                        Radius.circular(UmoRadius.datePill),
                      ),
                    ),
                    child: AnimatedDefaultTextStyle(
                      duration: UmoMotion.select,
                      style: UmoType.body.copyWith(
                        color: open ? UmoColors.primary : UmoColors.text,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      child: Text(value, textAlign: TextAlign.center),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens [child] (a wheel) under its row in 200 ms and folds it away again;
/// Reduce Motion shows and hides it at once.
class WheelReveal extends StatelessWidget {
  const WheelReveal({super.key, required this.open, required this.child});

  final bool open;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final duration = UmoMotion.reduced(context)
        ? Duration.zero
        : UmoMotion.expand;
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: UmoMotion.ease,
      switchOutCurve: UmoMotion.ease,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) => SizeTransition(
        sizeFactor: animation,
        alignment: Alignment.topLeft,
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: open
          ? KeyedSubtree(key: const ValueKey(true), child: child)
          : const SizedBox(key: ValueKey(false), width: double.infinity),
    );
  }
}

/// A "Year" section for filter sheets (Canvas 0 "Date picker · year"): the
/// YEAR header, then a card with the Year row and its single wheel ("Any
/// year", then [maxYear] back to [minYear]), open at first by default.
class YearPickerSection extends StatefulWidget {
  const YearPickerSection({
    super.key,
    required this.value,
    required this.onChanged,
    required this.maxYear,
    this.minYear = 2024,
    this.allowAny = true,
    this.initiallyOpen = true,
  });

  final int? value;
  final ValueChanged<int?> onChanged;
  final int maxYear;
  final int minYear;
  final bool allowAny;
  final bool initiallyOpen;

  @override
  State<YearPickerSection> createState() => _YearPickerSectionState();
}

class _YearPickerSectionState extends State<YearPickerSection> {
  late bool _open = widget.initiallyOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.periodYear,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          UmoSectionHeader(
            l10n.periodYear,
            caps: true,
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
          RangeCard(
            children: [
              DatePillRow(
                label: l10n.periodYear,
                value: widget.value?.toString() ?? l10n.periodAnyYear,
                open: _open,
                onTap: () => setState(() => _open = !_open),
              ),
              WheelReveal(
                open: _open,
                child: YearWheel(
                  value: widget.value,
                  onChanged: widget.onChanged,
                  maxYear: widget.maxYear,
                  minYear: widget.minYear,
                  allowAny: widget.allowAny,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
