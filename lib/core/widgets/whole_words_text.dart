import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Text that wraps only between words: when its longest word is wider than
/// the line (largest text sizes, long rw/fr words), the scale drops just
/// enough for that word to fit, never below [minScale].
class WholeWordsText extends StatelessWidget {
  const WholeWordsText(
    this.text, {
    super.key,
    required this.style,
    this.textScaler,
    this.textAlign,
    this.minScale = 1,
  }) : span = null,
       measureStyle = null;

  /// [span] is drawn; [text] (its plain text) and [measureStyle] (the
  /// widest style used in it) decide the scale.
  const WholeWordsText.rich(
    InlineSpan this.span, {
    super.key,
    required this.text,
    required this.style,
    this.measureStyle,
    this.textAlign,
    this.minScale = 1,
  }) : textScaler = null;

  final String text;
  final InlineSpan? span;
  final TextStyle? measureStyle;
  final TextStyle style;

  /// Defaults to the screen's scaler.
  final TextScaler? textScaler;
  final TextAlign? textAlign;
  final double minScale;

  @override
  Widget build(BuildContext context) {
    final base = textScaler ?? MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final scaler = _fitted(context, base, constraints.maxWidth);
        final rich = span;
        return rich == null
            ? Text(text, style: style, textAlign: textAlign, textScaler: scaler)
            : Text.rich(
                rich,
                style: style,
                textAlign: textAlign,
                textScaler: scaler,
              );
      },
    );
  }

  TextScaler _fitted(BuildContext context, TextScaler base, double width) {
    if (!width.isFinite) return base;
    var drawn = DefaultTextStyle.of(context).style
        .merge(style)
        .merge(measureStyle);
    if (MediaQuery.boldTextOf(context)) {
      drawn = drawn.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    var widest = 0.0;
    for (final word in words) {
      final painter = TextPainter(
        text: TextSpan(text: word, style: drawn),
        textDirection: Directionality.of(context),
        textScaler: base,
        locale: Localizations.maybeLocaleOf(context),
        maxLines: 1,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    final room = width - 1;
    if (widest <= room) return base;
    final size = drawn.fontSize ?? 14;
    final scale = base.scale(size) / size * room / widest;
    return TextScaler.linear(math.max(scale, minScale));
  }
}
