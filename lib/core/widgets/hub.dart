import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/count_badge.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/whole_words_text.dart';

/// White 20 pt card with the layered soft shadow; no hairline edge.
class UmoCard extends StatelessWidget {
  const UmoCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: UmoColors.surface,
        borderRadius: BorderRadius.circular(UmoRadius.card),
        boxShadow: UmoShadow.card,
      ),
      child: child,
    );
  }
}

class UmoSectionTitle extends StatelessWidget {
  const UmoSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Semantics(
        header: true,
        child: Text(text, style: UmoType.sectionTitle),
      ),
    );
  }
}

class HubItem {
  const HubItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.note,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  /// Trailing figure, e.g. "5 open".
  final String? note;
}

/// A card of navigation rows: grey icon tile, title, optional note, chevron.
class HubList extends StatelessWidget {
  const HubList({super.key, required this.items});

  final List<HubItem> items;

  @override
  Widget build(BuildContext context) {
    return UmoCard(
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, thickness: 1, color: UmoColors.hairline),
            HubRow(item: items[i]),
          ],
        ],
      ),
    );
  }
}

/// One [HubList] row; also used alone inside another card (Client loans'
/// "Charged loans" row under its total).
class HubRow extends StatelessWidget {
  const HubRow({super.key, required this.item});

  final HubItem item;

  @override
  Widget build(BuildContext context) {
    final large = umoLargeText(context);
    final note = item.note;
    return Pressable(
      onTap: item.onTap,
      scale: 1,
      color: UmoColors.surface,
      pressedColor: UmoColors.surfacePressed,
      semanticLabel: item.note == null
          ? item.title
          : '${item.title}, ${item.note}',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
          child: Row(
            spacing: 12,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: UmoColors.tile,
                  borderRadius: BorderRadius.circular(UmoRadius.tile),
                ),
                child: Icon(item.icon, size: 20, color: UmoColors.tileIcon),
              ),
              // The row's label already reads the title and note; at large
              // text the note moves under the title so the title keeps room.
              Expanded(
                child: ExcludeSemantics(
                  child: large && note != null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            WholeWordsText(
                              item.title,
                              style: UmoType.bodyStrong,
                            ),
                            Text(note, style: UmoType.metaTabular),
                          ],
                        )
                      : WholeWordsText(item.title, style: UmoType.bodyStrong),
                ),
              ),
              if (note != null && !large)
                ExcludeSemantics(child: Text(note, style: UmoType.metaTabular)),
              const Icon(
                Symbols.chevron_right_rounded,
                size: 20,
                color: UmoColors.chevron,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A round quick action with a two-word label (both lines wrap, centred).
/// Actions that create something carry the blue + badge; a [count] above 0
/// shows the blue count badge, which pops when it changes. [semanticLabel]
/// replaces the default "first second, count" ("Record a payment made").
class QuickAction extends StatelessWidget {
  const QuickAction({
    super.key,
    required this.icon,
    required this.first,
    required this.second,
    required this.onTap,
    this.adds = false,
    this.count,
    this.semanticLabel,
  });

  final IconData icon;
  final String first;
  final String second;
  final VoidCallback onTap;
  final bool adds;
  final int? count;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final showCount = count != null && count! > 0;
    return Pressable(
      onTap: onTap,
      scale: 0.94,
      haptic: UmoHaptic.light,
      semanticLabel:
          semanticLabel ?? '$first $second${showCount ? ', $count' : ''}',
      excludeSemantics: true,
      child: Column(
        spacing: 8,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: const BoxDecoration(
              color: UmoColors.surface,
              shape: BoxShape.circle,
              boxShadow: UmoShadow.quickAction,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Icon(icon, size: 28, color: UmoColors.primary),
                if (adds)
                  const Positioned(right: -3, bottom: -3, child: _PlusBadge()),
                if (showCount)
                  Positioned(
                    right: -3,
                    top: -3,
                    child: CountBadge(count: count!, tone: CountBadgeTone.blue),
                  ),
              ],
            ),
          ),
          Column(
            children: [
              Text(
                first,
                style: UmoType.quickActionTitle,
                textAlign: TextAlign.center,
              ),
              Text(
                second,
                style: UmoType.quickActionSub,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 24 pt blue disc with a white + (weight 600) and a 2.5 pt page-colour ring.
class _PlusBadge extends StatelessWidget {
  const _PlusBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: const BoxDecoration(
        color: UmoColors.primary,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: UmoColors.page, spreadRadius: 2.5)],
      ),
      alignment: Alignment.center,
      child: const Icon(
        Symbols.add_rounded,
        size: 18,
        weight: 600,
        color: UmoColors.onPrimary,
      ),
    );
  }
}

/// Four columns; fewer actions are centred at the same size and spacing. Drops
/// to two columns, then one, whenever the widest label word would not fit, so
/// words wrap whole instead of breaking. Never four at the accessibility sizes.
class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({super.key, required this.actions});

  final List<QuickAction> actions;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final large = scaler.scale(17) > 17 * 1.35;
    final direction = Directionality.of(context);
    double widestWord(String text, TextStyle style) {
      var widest = 0.0;
      for (final word in text.split(RegExp(r'\s+'))) {
        if (word.isEmpty) continue;
        final painter = TextPainter(
          text: TextSpan(text: word, style: style),
          textDirection: direction,
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        widest = math.max(widest, painter.width);
        painter.dispose();
      }
      return widest;
    }

    final word = actions.fold<double>(
      0,
      (m, a) => math.max(
        m,
        math.max(
          widestWord(a.first, UmoType.quickActionTitle),
          widestWord(a.second, UmoType.quickActionSub),
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        // A hair under the exact share, so rounding never wraps the last one.
        double cellFor(int columns) =>
            (constraints.maxWidth - 4 * (columns - 1)) / columns - 0.01;
        final columns = [
          if (!large) 4,
          2,
        ].firstWhere((c) => cellFor(c) >= word, orElse: () => 1);
        final cell = cellFor(columns);
        return Wrap(
          alignment: WrapAlignment.center,
          spacing: 4,
          runSpacing: 16,
          children: [for (final a in actions) SizedBox(width: cell, child: a)],
        );
      },
    );
  }
}
