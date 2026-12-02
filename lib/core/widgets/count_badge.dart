import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';

enum CountBadgeTone {
  /// Out of stock on the bar's circle button (#EF4444).
  red,

  /// Open tabs on a quick action (#2563EB).
  blue,

  /// "3 pending" inside Purchases' Pending tab (".cbadge"): #FEF3C7 with
  /// #92400E 12/20 700, padding 0 6, no ring.
  amber,
}

/// A 20 pt count pill with a 2 pt ring in the page colour. Pops (1 → 1.15 → 1)
/// and cross-fades the number when [count] changes; Reduce Motion swaps it in
/// place. Hidden from screen readers: the control's label carries the count.
/// Place it at top −3 / right −3 of its circle; the [CountBadgeTone.amber]
/// one sits inline, 6 pt after a tab's label, and has no ring.
class CountBadge extends StatefulWidget {
  const CountBadge({
    super.key,
    required this.count,
    this.tone = CountBadgeTone.red,
    this.ringColor = UmoColors.page,
  });

  final int count;
  final CountBadgeTone tone;
  final Color ringColor;

  @override
  State<CountBadge> createState() => _CountBadgeState();
}

class _CountBadgeState extends State<CountBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: UmoMotion.badgePop,
  );
  late final Animation<double> _scale = TweenSequence([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 1.15,
      ).chain(CurveTween(curve: UmoMotion.ease)),
      weight: 40,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.15,
        end: 1.0,
      ).chain(CurveTween(curve: UmoMotion.ease)),
      weight: 60,
    ),
  ]).animate(_pop);

  @override
  void didUpdateWidget(CountBadge old) {
    super.didUpdateWidget(old);
    if (old.count != widget.count && !UmoMotion.reduced(context)) {
      _pop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    final text = widget.count > 99 ? '99+' : '${widget.count}';
    final amber = widget.tone == CountBadgeTone.amber;
    final (Color fill, Color fg) = switch (widget.tone) {
      CountBadgeTone.red => (UmoColors.badgeRed, UmoColors.onPrimary),
      CountBadgeTone.blue => (UmoColors.primary, UmoColors.onPrimary),
      CountBadgeTone.amber => (UmoColors.badgeAmber, UmoColors.onBadgeAmber),
    };
    final fontSize = amber ? 12.0 : 11.0;
    return ExcludeSemantics(
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          constraints: const BoxConstraints(minWidth: 20),
          height: 20,
          padding: EdgeInsets.symmetric(horizontal: amber ? 6 : 5),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(10),
            boxShadow: amber
                ? null
                : [BoxShadow(color: widget.ringColor, spreadRadius: 2)],
          ),
          alignment: Alignment.center,
          child: AnimatedSwitcher(
            duration: reduced ? Duration.zero : UmoMotion.select,
            child: Text(
              text,
              key: ValueKey(text),
              textScaler: TextScaler.noScaling,
              style: UmoType.caption.copyWith(
                fontSize: fontSize,
                height: 20 / fontSize,
                fontWeight: FontWeight.w700,
                color: fg,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
