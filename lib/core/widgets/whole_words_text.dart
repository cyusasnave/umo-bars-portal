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
  });

  final String text;
  final TextStyle style;

  /// Defaults to the screen's scaler.
  final TextScaler? textScaler;
  final TextAlign? textAlign;
  final double minScale;

  @override
  Widget build(BuildContext context) {
    final base = textScaler ?? MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, constraints) => Text(
        text,
        style: style,
        textAlign: textAlign,
        textScaler: _fitted(context, base, constraints.maxWidth),
      ),
    );
  }

  TextScaler _fitted(BuildContext context, TextScaler base, double width) {
    if (!width.isFinite) return base;
    var drawn = DefaultTextStyle.of(context).style.merge(style);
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
