import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';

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
            _HubRow(item: items[i]),
          ],
        ],
      ),
    );
  }
}

class _HubRow extends StatelessWidget {
  const _HubRow({required this.item});

  final HubItem item;

  @override
  Widget build(BuildContext context) {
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
              // The row's label already reads the title and note.
              Expanded(
                child: ExcludeSemantics(
                  child: Text(item.title, style: UmoType.bodyStrong),
                ),
              ),
              if (item.note != null)
                ExcludeSemantics(
                  child: Text(item.note!, style: UmoType.metaTabular),
                ),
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

/// A round quick action with a two-word label. Actions that create something
/// carry the blue + badge; [count] shows a number badge instead.
class QuickAction extends StatelessWidget {
  const QuickAction({
    super.key,
    required this.icon,
    required this.first,
    required this.second,
    required this.onTap,
    this.adds = false,
    this.count,
  });

  final IconData icon;
  final String first;
  final String second;
  final VoidCallback onTap;
  final bool adds;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.94,
      haptic: UmoHaptic.light,
      semanticLabel: '$first $second${count != null ? ', $count' : ''}',
      // The label already reads both lines and the count.
      child: ExcludeSemantics(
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
                    const Positioned(
                      right: -3,
                      bottom: -3,
                      child: _Badge.plus(),
                    ),
                  if (count != null)
                    Positioned(right: -3, top: -3, child: _Badge.count(count!)),
                ],
              ),
            ),
            Column(
              children: [
                Text(
                  first,
                  style: UmoType.quickActionTitle,
                  maxLines: 1,
                  softWrap: false,
                ),
                Text(
                  second,
                  style: UmoType.quickActionSub,
                  maxLines: 1,
                  softWrap: false,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge.plus() : count = null;
  const _Badge.count(int this.count);

  final int? count;

  @override
  Widget build(BuildContext context) {
    final isPlus = count == null;
    return Container(
      constraints: BoxConstraints(minWidth: isPlus ? 24 : 20),
      height: isPlus ? 24 : 20,
      padding: EdgeInsets.symmetric(horizontal: isPlus ? 0 : 5),
      decoration: BoxDecoration(
        color: UmoColors.primary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: UmoColors.page, width: isPlus ? 2.5 : 2),
      ),
      alignment: Alignment.center,
      child: isPlus
          ? const Icon(
              Symbols.add_rounded,
              size: 18,
              weight: 600,
              color: UmoColors.onPrimary,
            )
          : Text(
              '$count',
              style: UmoType.caption.copyWith(
                fontSize: 11,
                height: 1,
                fontWeight: FontWeight.w700,
                color: UmoColors.onPrimary,
              ),
            ),
    );
  }
}

/// Four columns; fewer actions are centred at the same size and spacing.
class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({super.key, required this.actions});

  final List<QuickAction> actions;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cell = (constraints.maxWidth - 12) / 4;
        return Row(
          mainAxisAlignment: actions.length < 4
              ? MainAxisAlignment.center
              : MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [for (final a in actions) SizedBox(width: cell, child: a)],
        );
      },
    );
  }
}
