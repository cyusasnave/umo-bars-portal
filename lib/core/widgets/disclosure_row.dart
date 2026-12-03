import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';

/// A tree row whose children open under it (Canvas 8 Resources): the row
/// itself opens the record ([onTap], padding 12 10 12 16 around [content]);
/// a separate 56 pt button on the right ([onToggle]) shows or hides
/// [children] (expand_more 22 #71717A turning 180°, read as [toggleLabel]
/// with its expanded state). Without [onToggle] the row ends in the
/// chevron instead. The children block (#FAFAFA) opens with AnimatedSize
/// and a fade in 200 ms; with Reduce Motion it appears without moving.
///
/// Put rows in a card with hairlines between them (`DividedRows`), and
/// children as [DisclosureChildRow]s.
class DisclosureRow extends StatelessWidget {
  const DisclosureRow({
    super.key,
    required this.content,
    required this.onTap,
    required this.semanticLabel,
    this.expanded = false,
    this.onToggle,
    this.toggleLabel,
    this.children = const [],
  });

  /// The leading tile and texts (they wrap; names are never cut).
  final Widget content;
  final VoidCallback onTap;

  /// "{name}, {meta}, {policy}".
  final String semanticLabel;
  final bool expanded;
  final VoidCallback? onToggle;

  /// "Show 3 child resources of Inventory" / "Hide …".
  final String? toggleLabel;
  final List<Widget> children;

  /// The open children block's fill.
  static const childBackground = Color(0xFFFAFAFA);

  @override
  Widget build(BuildContext context) {
    final duration = UmoMotion.reduced(context)
        ? Duration.zero
        : UmoMotion.expand;
    final toggle = onToggle;
    final open = expanded && children.isNotEmpty;

    final row = Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
        child: toggle != null
            ? content
            : Row(
                spacing: 10,
                children: [
                  Expanded(child: content),
                  const UmoChevron(),
                ],
              ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (toggle == null)
          row
        else
          // The row is at least 60 pt (tile + padding), so it sets the
          // height and the 56 pt button centres beside it.
          Row(
            children: [
              Expanded(child: row),
              Pressable(
                onTap: toggle,
                haptic: UmoHaptic.selection,
                expanded: expanded,
                semanticLabel: toggleLabel,
                excludeSemantics: true,
                child: SizedBox.square(
                  dimension: 56,
                  child: Center(
                    child: AnimatedRotation(
                      turns: expanded ? 0.5 : 0,
                      duration: duration,
                      curve: UmoMotion.ease,
                      child: const Icon(
                        Symbols.expand_more_rounded,
                        size: 22,
                        color: UmoColors.textTertiary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        AnimatedSize(
          duration: duration,
          curve: UmoMotion.ease,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: duration,
            switchInCurve: UmoMotion.ease,
            layoutBuilder: (current, previous) => Stack(
              children: [
                for (final p in previous)
                  Positioned(left: 0, right: 0, top: 0, child: p),
                ?current,
              ],
            ),
            child: open
                ? ColoredBox(
                    key: const ValueKey(true),
                    color: childBackground,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
                    ),
                  )
                : const SizedBox(key: ValueKey(false), width: double.infinity),
          ),
        ),
      ],
    );
  }
}

/// A child in an open [DisclosureRow] (".orow" in the #FAFAFA block): a
/// hairline above, padding 12 10 12 64 (+16 per [depth] past the first),
/// the 16/22 500 [title] (wraps) over its 14/19 #52525B tabular [meta]
/// 3 pt lower, then the chevron. Opens the record with [onTap].
class DisclosureChildRow extends StatelessWidget {
  const DisclosureChildRow({
    super.key,
    required this.title,
    required this.onTap,
    required this.semanticLabel,
    this.meta,
    this.depth = 1,
  });

  final String title;
  final String? meta;
  final VoidCallback onTap;

  /// "{name}, child of {parent}, {meta}".
  final String semanticLabel;

  /// 1 under a top-level row, 2 under a child, …
  final int depth;

  @override
  Widget build(BuildContext context) {
    final meta = this.meta;
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: UmoColors.hairline)),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            64 + 16.0 * (depth - 1).clamp(0, 8),
            12,
            10,
            12,
          ),
          child: Row(
            spacing: 10,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Text(
                      title,
                      style: UmoType.bodyStrong.copyWith(
                        fontSize: 16,
                        height: 22 / 16,
                      ),
                    ),
                    if (meta != null) Text(meta, style: _metaStyle),
                  ],
                ),
              ),
              const UmoChevron(),
            ],
          ),
        ),
      ),
    );
  }
}

final _metaStyle = UmoType.hint.copyWith(
  fontFeatures: const [FontFeature.tabularFigures()],
);
