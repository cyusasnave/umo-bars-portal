import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/count_badge.dart';

/// A count beside a tab's label (Purchases' "Pending from app 3"): the amber
/// [CountBadge] 6 pt after the label, read as part of the tab ([label]:
/// "3 pending"). Hidden at 0.
typedef TabBadge = ({int count, String label});

/// Canvas 3 text tabs (".gseg": Open · Paid · Closed): equal columns over a
/// 1 pt #E4E4E7 hairline, labels 16/20 500 #52525B, the current one 600
/// #2563EB with a 3 pt blue indicator inset 20 pt from its column's sides.
/// The indicator slides 250 ms (jumps under Reduce Motion), labels change
/// colour in 150 ms, a new tab plays the selection haptic. Tapping the
/// current tab does nothing.
///
/// Drawn 44 pt tall on the board; this box is 48 pt ([hitSlop] more above
/// and below) so each tab is a 48 pt target, so place it 2 pt further out
/// than the board's margins. Labels wrap at the largest text sizes and the
/// row grows.
///
/// [badges] puts a [TabBadge] after a tab's label (pops when its count
/// changes); leave a tab out of the map while its count is unknown.
class UmoTextTabs<T> extends StatelessWidget {
  const UmoTextTabs({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onChanged,
    this.semanticLabel,
    this.badges,
  });

  final List<(T value, String label)> tabs;
  final T selected;
  final ValueChanged<T> onChanged;

  /// The tab list's name ("Orders").
  final String? semanticLabel;
  final Map<T, TabBadge>? badges;

  TabBadge? _badgeOf(T value) {
    final badge = badges?[value];
    return badge == null || badge.count <= 0 ? null : badge;
  }

  static const hitSlop = 2.0;
  static const _drawn = 44.0;
  static const _indicatorInset = 20.0;

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    final index = tabs.indexWhere((t) => t.$1 == selected);
    final localizations = MaterialLocalizations.of(context);
    return Semantics(
      role: SemanticsRole.tabBar,
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final column = constraints.maxWidth / tabs.length;
          final scaler = _fitWords(context, column - 12);
          return Stack(
            children: [
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < tabs.length; i++)
                      Expanded(
                        child: _Tab(
                          label: tabs[i].$2,
                          badge: _badgeOf(tabs[i].$1),
                          selected: i == index,
                          textScaler: scaler,
                          semanticHint: localizations.tabLabel(
                            tabIndex: i + 1,
                            tabCount: tabs.length,
                          ),
                          onTap: () {
                            if (i == index) return;
                            UmoHaptic.selection.play();
                            onChanged(tabs[i].$1);
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const Positioned(
                left: 0,
                right: 0,
                bottom: hitSlop,
                height: 1,
                child: IgnorePointer(
                  child: ColoredBox(color: UmoColors.hairline),
                ),
              ),
              if (index >= 0)
                AnimatedPositioned(
                  duration: reduced ? Duration.zero : UmoMotion.close,
                  curve: UmoMotion.ease,
                  left: column * index + _indicatorInset,
                  width: (column - _indicatorInset * 2).clamp(
                    0.0,
                    double.infinity,
                  ),
                  bottom: hitSlop,
                  height: 3,
                  child: const IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: UmoColors.primary,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// The user's text size, eased down only as far as needed for the longest
  /// word to fit its column (less a badge beside it), so labels wrap between
  /// words, never inside one.
  TextScaler _fitWords(BuildContext context, double room) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final style = _Tab._style.copyWith(fontWeight: FontWeight.w600);
    double measure(String text, TextStyle style, TextScaler scaler) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    // The smallest share of each tab's own room its widest word may take.
    var fit = double.infinity;
    for (final (value, label) in tabs) {
      var tabRoom = room;
      final badge = _badgeOf(value);
      if (badge != null) {
        final count = badge.count > 99 ? '99+' : '${badge.count}';
        final figure = measure(
          count,
          UmoType.caption.copyWith(fontSize: 12, fontWeight: FontWeight.w700),
          TextScaler.noScaling,
        );
        tabRoom -= _Tab.badgeGap + math.max(20, figure + 12);
      }
      var widest = 0.0;
      for (final word in label.split(RegExp(r'\s+'))) {
        if (word.isEmpty) continue;
        widest = math.max(widest, measure(word, style, scaler));
      }
      if (widest > 0) fit = math.min(fit, tabRoom / widest);
    }
    if (fit >= 1) return scaler;
    if (fit <= 0) return scaler;
    final size = _Tab._style.fontSize!;
    return TextScaler.linear(scaler.scale(size) / size * fit * 0.99);
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.badge,
    required this.selected,
    required this.textScaler,
    required this.semanticHint,
    required this.onTap,
  });

  final String label;
  final TabBadge? badge;
  final bool selected;
  final TextScaler textScaler;

  static const badgeGap = 6.0;

  /// "Tab 1 of 3".
  final String semanticHint;
  final VoidCallback onTap;

  static final _style = UmoType.body.copyWith(
    fontSize: 16,
    height: 20 / 16,
    fontWeight: FontWeight.w500,
    color: UmoColors.textSecondary,
  );

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    return Semantics(
      role: SemanticsRole.tab,
      selected: selected,
      button: true,
      label: [label, ?badge?.label, semanticHint].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        // The 2 pt slop above and below is part of the tab's target.
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: UmoTextTabs.hitSlop),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: UmoTextTabs._drawn),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: Center(child: _label(reduced)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(bool reduced) {
    final text = AnimatedDefaultTextStyle(
      duration: reduced ? Duration.zero : UmoMotion.select,
      curve: UmoMotion.ease,
      style: selected
          ? _style.copyWith(
              fontWeight: FontWeight.w600,
              color: UmoColors.primary,
            )
          : _style,
      textAlign: TextAlign.center,
      child: Text(label, textScaler: textScaler),
    );
    final badge = this.badge;
    if (badge == null) return text;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: badgeGap,
      children: [
        Flexible(child: text),
        CountBadge(count: badge.count, tone: CountBadgeTone.amber),
      ],
    );
  }
}
