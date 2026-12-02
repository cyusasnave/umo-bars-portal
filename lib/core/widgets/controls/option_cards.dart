import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';

/// One card of an [OptionCardScroller]: [icon] and [title] drawn, the
/// portal's help text read as [semanticHint] only (no visible description).
class OptionCardItem<T> {
  const OptionCardItem({
    required this.value,
    required this.icon,
    required this.title,
    this.semanticHint,
  });

  final T value;
  final IconData icon;
  final String title;
  final String? semanticHint;
}

/// The sideways option picker (.hscroll / .htile: the product form's Pricing
/// structure). It bleeds to the screen edges (it undoes the 16 pt gutter),
/// padding 4 16 10 16, cards 10 pt apart that snap to their starts. Each
/// card is 136 wide, at least 112 tall, radius 18, white with the field
/// shadow, padding 14: the 40 pt #F4F4F5 radius 12 tile with the 24 pt
/// #3F3F46 glyph on top, the 16/21 600 title at the bottom. Selected:
/// #EFF6FF with a 1.5 pt #2563EB ring, the tile #DBEAFE / #1D4ED8, the title
/// #1D4ED8 and the filled check_circle (22) at 12/12. Pressed 0.97. At large
/// sizes the cards grow taller together and titles wrap between words. A
/// radio group for screen readers; nothing is chosen while [value] is null.
class OptionCardScroller<T> extends StatelessWidget {
  const OptionCardScroller({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.gutter = 16,
  });

  final List<OptionCardItem<T>> items;
  final T? value;
  final ValueChanged<T>? onChanged;
  final String? semanticLabel;

  /// The side margin of the column it sits in, which it bleeds through.
  final double gutter;

  static const cardWidth = 136.0;
  static const gap = 10.0;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: _Bleed(
        gutter: gutter,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const _SnapPhysics(extent: cardWidth + gap),
          padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 10),
          clipBehavior: Clip.none,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: [
                for (final item in items)
                  _OptionCard<T>(
                    item: item,
                    selected: item.value == value,
                    onTap: onChanged == null
                        ? null
                        : () {
                            UmoHaptic.selection.play();
                            onChanged(item.value);
                          },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lays [child] out [gutter] wider on both sides, so it reaches the screen
/// edges from inside a padded column.
class _Bleed extends StatelessWidget {
  const _Bleed({required this.gutter, required this.child});

  final double gutter;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => OverflowBox(
        alignment: Alignment.center,
        minWidth: constraints.maxWidth + 2 * gutter,
        maxWidth: constraints.maxWidth + 2 * gutter,
        fit: OverflowBoxFit.deferToChild,
        child: child,
      ),
    );
  }
}

class _OptionCard<T> extends StatelessWidget {
  const _OptionCard({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final OptionCardItem<T> item;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final duration = UmoMotion.reduced(context)
        ? Duration.zero
        : UmoMotion.select;
    final shape = BorderRadius.circular(18);
    final titleStyle = UmoType.presetLabel.copyWith(
      color: selected ? UmoColors.primaryPressed : UmoColors.text,
    );
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: item.title,
      hint: item.semanticHint,
      onTap: onTap,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        button: false,
        child: AnimatedContainer(
          duration: duration,
          curve: UmoMotion.ease,
          width: OptionCardScroller.cardWidth,
          constraints: const BoxConstraints(minHeight: 112),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? UmoColors.primarySubtle : UmoColors.surface,
            borderRadius: shape,
            boxShadow: UmoShadow.field,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: shape,
            border: Border.all(
              color: selected ? UmoColors.primary : const Color(0x002563EB),
              width: 1.5,
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: 12,
                children: [
                  AnimatedContainer(
                    duration: duration,
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: selected ? UmoColors.spinnerTrack : UmoColors.tile,
                      borderRadius: BorderRadius.circular(UmoRadius.control),
                    ),
                    child: Icon(
                      item.icon,
                      size: 24,
                      color: selected
                          ? UmoColors.primaryPressed
                          : UmoColors.tileIcon,
                    ),
                  ),
                  Text(
                    item.title,
                    style: titleStyle,
                    textScaler: _wholeWords(context, item.title, titleStyle),
                  ),
                ],
              ),
              Positioned(
                top: -2,
                right: -2,
                child: AnimatedOpacity(
                  duration: duration,
                  opacity: selected ? 1 : 0,
                  child: const Icon(
                    Symbols.check_circle_rounded,
                    fill: 1,
                    size: 22,
                    color: UmoColors.primary,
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

/// The screen's text scaler, lowered just enough for the longest word of
/// [text] to fit the card's 108 pt (as `WholeWordsText`, which can't sit
/// under the scroller's intrinsic height).
TextScaler _wholeWords(BuildContext context, String text, TextStyle style) {
  final base = MediaQuery.textScalerOf(context);
  const room = OptionCardScroller.cardWidth - 28 - 1;
  var widest = 0.0;
  for (final word in text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty)) {
    final painter = TextPainter(
      text: TextSpan(text: word, style: style),
      textDirection: Directionality.of(context),
      textScaler: base,
      maxLines: 1,
    )..layout();
    widest = math.max(widest, painter.width);
    painter.dispose();
  }
  if (widest <= room) return base;
  final size = style.fontSize ?? 16;
  return TextScaler.linear(base.scale(size) / size * room / widest);
}

/// Settles on the nearest card start ([extent] apart), like CSS
/// `scroll-snap-type: x mandatory` with `scroll-padding: 0 16px`.
class _SnapPhysics extends ScrollPhysics {
  const _SnapPhysics({required this.extent, super.parent});

  final double extent;

  @override
  _SnapPhysics applyTo(ScrollPhysics? ancestor) =>
      _SnapPhysics(extent: extent, parent: buildParent(ancestor));

  double _target(ScrollMetrics position, double velocity) {
    final tolerance = toleranceFor(position);
    var page = position.pixels / extent;
    if (velocity < -tolerance.velocity) {
      page -= 0.5;
    } else if (velocity > tolerance.velocity) {
      page += 0.5;
    }
    return (page.roundToDouble() * extent).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tolerance = toleranceFor(position);
    final target = _target(position, velocity);
    if ((target - position.pixels).abs() < tolerance.distance) return null;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity,
      tolerance: tolerance,
    );
  }

  @override
  bool get allowImplicitScrolling => false;
}
