import 'dart:async';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';

/// Text that changes the Canvas 9 "Figures change" way: the old text fades
/// out moving up 4 pt (100 ms), the new one fades in from 4 pt below
/// (150 ms), [index] × 30 ms after the first. Never counts up or rolls; Reduce
/// Motion swaps it in place. Use it for amounts, the period label and card
/// titles ("Today’s sales" → "Yesterday’s sales").
class ChangingText extends StatefulWidget {
  const ChangingText(
    this.text, {
    super.key,
    this.style,
    this.index = 0,
    this.textAlign,
    this.maxLines,
    this.softWrap,
  });

  final String text;
  final TextStyle? style;
  final int index;
  final TextAlign? textAlign;
  final int? maxLines;
  final bool? softWrap;

  @override
  State<ChangingText> createState() => _ChangingTextState();
}

class _ChangingTextState extends State<ChangingText> {
  late String _shown = widget.text;
  Timer? _delay;

  @override
  void didUpdateWidget(ChangingText old) {
    super.didUpdateWidget(old);
    if (widget.text == _shown) {
      _delay?.cancel();
      return;
    }
    _delay?.cancel();
    final steps = widget.index.clamp(0, UmoMotion.staggerMax - 1);
    if (UmoMotion.reduced(context) || steps == 0) {
      _shown = widget.text;
      return;
    }
    _delay = Timer(UmoMotion.stagger * steps, () {
      if (mounted) setState(() => _shown = widget.text);
    });
  }

  @override
  void dispose() {
    _delay?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    final alignment = switch (widget.textAlign) {
      TextAlign.center => AlignmentDirectional.center,
      TextAlign.end || TextAlign.right => AlignmentDirectional.centerEnd,
      _ => AlignmentDirectional.centerStart,
    };
    return AnimatedSwitcher(
      duration: reduced ? Duration.zero : UmoMotion.figureIn,
      reverseDuration: reduced ? Duration.zero : UmoMotion.figureOut,
      switchInCurve: UmoMotion.ease,
      switchOutCurve: UmoMotion.easeIn,
      layoutBuilder: (current, previous) => Stack(
        alignment: alignment,
        children: [
          for (final p in previous)
            Positioned.fill(
              child: Align(alignment: alignment, child: p),
            ),
          ?current,
        ],
      ),
      transitionBuilder: (child, animation) {
        final incoming = child.key == ValueKey(_shown);
        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) => Opacity(
            opacity: animation.value.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(
                0,
                (incoming ? 1 : -1) *
                    UmoMotion.figureShift *
                    (1 - animation.value),
              ),
              child: child,
            ),
          ),
          child: child,
        );
      },
      child: Text(
        _shown,
        key: ValueKey(_shown),
        style: widget.style,
        textAlign: widget.textAlign,
        maxLines: widget.maxLines,
        softWrap: widget.softWrap,
      ),
    );
  }
}

/// An amount in full (`RWF 1,284,500`; null or NaN reads `RWF 0`) that
/// changes with the figures motion.
class MoneyText extends StatelessWidget {
  const MoneyText(
    this.amount, {
    super.key,
    this.currency = 'RWF',
    this.style,
    this.index = 0,
  });

  final num? amount;
  final String currency;
  final TextStyle? style;
  final int index;

  @override
  Widget build(BuildContext context) {
    return ChangingText(
      formatMoney(amount, currency: currency),
      style: style ?? UmoType.amount,
      index: index,
      softWrap: false,
    );
  }
}

/// A record's big amount (Canvas 3 sale total): the currency 17/22 600
/// #52525B, 6 pt, then the figure 34/41 700 (−0.02 em, tabular) on the same
/// baseline. The figure changes with the figures motion and never wraps (it
/// shrinks to fit rather than abbreviate). Read as "RWF 9,500".
class MoneyHero extends StatelessWidget {
  const MoneyHero({
    super.key,
    required this.amount,
    this.currency = 'RWF',
    this.index = 0,
  });

  final num? amount;
  final String currency;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: formatMoney(amount, currency: currency),
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: 6,
          children: [
            Text(
              currency,
              style: UmoType.bodySemibold.copyWith(
                color: UmoColors.textSecondary,
              ),
            ),
            ChangingText(
              formatMoneyFigure(amount),
              index: index,
              softWrap: false,
              style: UmoType.heroAmount.copyWith(letterSpacing: -0.02 * 34),
            ),
          ],
        ),
      ),
    );
  }
}

/// The record total card (Canvas 3 sale screen): a white card, padding 16,
/// 10 pt apart: [label] 15/20 #52525B, the [MoneyHero], the [chips] wrapped
/// 6 apart, then [alert] ("RWF 5,500 still to pay") 15/20 600 #B91C1C. It
/// resizes smoothly when chips or the alert come and go. One node for screen
/// readers: "Total, RWF 9,500, Credit, Partially paid, RWF 5,500 still to
/// pay".
///
/// [footer] sits under the hero, before the chips (Canvas 5 transfer
/// details: a [FlowLine]); screen readers hear [footerLabel], or a
/// [FlowLine]'s own "From {from} to {to}".
class TotalCard extends StatelessWidget {
  const TotalCard({
    super.key,
    required this.label,
    required this.amount,
    this.currency = 'RWF',
    this.chips = const [],
    this.alert,
    this.footer,
    this.footerLabel,
  });

  final String label;
  final num? amount;
  final String currency;
  final List<StatusChip> chips;
  final String? alert;
  final Widget? footer;
  final String? footerLabel;

  @override
  Widget build(BuildContext context) {
    final alert = this.alert;
    final footer = this.footer;
    final footerLabel =
        this.footerLabel ??
        (footer is FlowLine ? footer.spokenLabel(context) : null);
    return Semantics(
      container: true,
      label: [
        label,
        formatMoney(amount, currency: currency),
        ?footerLabel,
        for (final chip in chips) chip.label,
        ?alert,
      ].join(', '),
      excludeSemantics: true,
      child: UmoCard(
        padding: const EdgeInsets.all(16),
        child: AnimatedSize(
          duration: UmoMotion.reduced(context)
              ? Duration.zero
              : UmoMotion.expand,
          curve: UmoMotion.ease,
          alignment: AlignmentDirectional.topStart,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Text(label, style: UmoType.meta),
              MoneyHero(amount: amount, currency: currency),
              ?footer,
              if (chips.isNotEmpty)
                Wrap(spacing: 6, runSpacing: 6, children: chips),
              if (alert != null)
                ChangingText(
                  alert,
                  index: 1,
                  style: UmoType.noticeLead.copyWith(
                    color: UmoColors.danger,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "{from} → {to}" (Canvas 5 transfer details): 17/22 500 names with an
/// arrow_forward 20 #71717A 8 pt either side; it wraps like a sentence,
/// names whole. Screen readers hear "From {from} to {to}".
class FlowLine extends StatelessWidget {
  const FlowLine({super.key, required this.from, required this.to});

  final String from;
  final String to;

  String spokenLabel(BuildContext context) =>
      context.l10n.finTransferLineA11y(from, to);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: spokenLabel(context),
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: from),
            const WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(
                  Symbols.arrow_forward_rounded,
                  size: 20,
                  color: UmoColors.textTertiary,
                ),
              ),
            ),
            TextSpan(text: to),
          ],
        ),
        style: UmoType.bodyStrong,
      ),
    );
  }
}

/// One figure of the sales card (".fig"): padding 8, radius 12, a label row
/// (18 pt coloured glyph, 15/20 #71717A label, and a 20 pt chevron at the far
/// right only when it opens something) over a 20/26 500 value that never
/// wraps (it shrinks to fit rather than abbreviate). Pressed #F4F4F5.
/// Canvas 8 adds [sub] (14/19 #52525B, 4 pt under the value, wraps:
/// "12 new", "3 on trial") and [valueStyle] (staff Home's 24/30 600).
class FigureTile extends StatelessWidget {
  const FigureTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.onTap,
    this.semanticLabel,
    this.index = 0,
    this.sub,
    this.valueStyle,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final VoidCallback? onTap;
  final String? sub;
  final TextStyle? valueStyle;

  /// "Total sales, RWF 1,284,500. Show breakdown"; defaults to "label, value".
  final String? semanticLabel;

  /// Position for the 30 ms stagger when the figures change.
  final int index;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Row(
            spacing: 6,
            children: [
              Icon(icon, size: 18, color: iconColor),
              if (onTap == null)
                Flexible(child: Text(label, style: UmoType.figureLabel))
              else ...[
                Expanded(child: Text(label, style: UmoType.figureLabel)),
                const Icon(
                  Symbols.chevron_right_rounded,
                  size: 20,
                  color: UmoColors.textTertiary,
                ),
              ],
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: ChangingText(
              value,
              style: valueStyle ?? UmoType.figureValue,
              index: index,
              softWrap: false,
            ),
          ),
          if (sub case final sub?)
            ChangingText(sub, style: UmoType.hint, index: index),
        ],
      ),
    );
    final tappable = onTap != null;
    // One tree whether or not it opens something, so the value keeps its
    // state (and its change motion) when that flips. A plain tile reads as
    // text, never as a disabled ("dimmed") button.
    return Semantics(
      container: true,
      button: tappable ? true : null,
      enabled: tappable ? true : null,
      label: semanticLabel ?? [label, value, ?sub].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        button: false,
        scale: 1,
        pressedColor: UmoColors.surfacePressed,
        borderRadius: BorderRadius.circular(UmoRadius.figure),
        child: content,
      ),
    );
  }
}

/// Two columns of [FigureTile]s: 6 pt between rows, 4 pt between columns.
/// One column at the accessibility text sizes, so labels wrap whole words.
class FigureGrid extends StatelessWidget {
  const FigureGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(17) > 17 * 1.35) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: children,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        for (var i = 0; i < children.length; i += 2)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Expanded(child: children[i]),
              Expanded(
                child: i + 1 < children.length
                    ? children[i + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
      ],
    );
  }
}

/// The sales card's 1.5 pt dashed #D4D8E3 line, 16 pt in from each side
/// (dashes measured from the board's Chrome render: a 4 pt period).
class DashedDivider extends StatelessWidget {
  const DashedDivider({
    super.key,
    this.color = UmoColors.dashedDivider,
    this.thickness = 1.5,
    this.indent = 16,
    this.dash = 2.7,
    this.gap = 1.3,
  });

  final Color color;
  final double thickness;
  final double indent;
  final double dash;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: indent),
        child: CustomPaint(
          size: Size(double.infinity, thickness),
          painter: _DashPainter(
            color: color,
            thickness: thickness,
            dash: dash,
            gap: gap,
          ),
        ),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter({
    required this.color,
    required this.thickness,
    required this.dash,
    required this.gap,
  });

  final Color color;
  final double thickness;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var x = 0.0; x < size.width; x += dash + gap) {
      canvas.drawRect(
        Rect.fromLTWH(x, 0, (x + dash).clamp(0, size.width) - x, thickness),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) =>
      old.color != color ||
      old.thickness != thickness ||
      old.dash != dash ||
      old.gap != gap;
}
