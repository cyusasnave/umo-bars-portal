import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/whole_words_text.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';

/// The open block under a parent menu (the board's #FAFAFA).
const _blockFill = Color(0xFFFAFAFA);

const _divider = Divider(height: 1, thickness: 1, color: UmoColors.hairline);

/// The tile glyph of a root menu, from its alias (or its first child's when
/// it is a pure parent, '#'). The API's iconify names can't be drawn.
IconData menuIconFor(AccessResource root) {
  var alias = root.alias;
  if (alias == '#' && root.children.isNotEmpty) {
    alias = root.children.first.alias;
  }
  final section = alias.split('/').where((s) => s.isNotEmpty).firstOrNull;
  return switch (section?.toLowerCase()) {
    'dashboard' => Symbols.dashboard_rounded,
    'orders' => Symbols.receipt_long_rounded,
    'inventory' => Symbols.inventory_2_rounded,
    'finance' => Symbols.account_balance_wallet_rounded,
    'reports' => Symbols.bar_chart_rounded,
    'administration' => Symbols.settings_rounded,
    _ => Symbols.folder_open_rounded,
  };
}

/// Permissions' "Menu structure" card (Canvas 7 Permissions): one row per
/// root, 1 pt lines between them. A leaf opens its resource; a parent only
/// expands (expand_more turns 180°, the #FAFAFA block opens in 200 ms) and
/// its block starts with "All of {name}" (the parent itself, in blue), then
/// its children; a child with children of its own expands the same way,
/// 16 pt further in. Names wrap. Reduce Motion opens without moving.
class MenuStructureCard extends StatelessWidget {
  const MenuStructureCard({
    super.key,
    required this.roots,
    required this.expanded,
    required this.onToggle,
    required this.onOpen,
  });

  final List<AccessResource> roots;

  /// Ids of the open parents.
  final Set<String> expanded;
  final ValueChanged<AccessResource> onToggle;
  final ValueChanged<AccessResource> onOpen;

  @override
  Widget build(BuildContext context) {
    return UmoCard(
      child: DividedRows(
        children: [
          for (final root in roots)
            root.isLeaf
                ? _MenuRow(
                    title: root.name,
                    leading: RowIcon.tile(menuIconFor(root)),
                    inset: 16,
                    minHeight: 56,
                    onTap: () => onOpen(root),
                  )
                : _Parent(
                    node: root,
                    depth: 0,
                    leading: RowIcon.tile(menuIconFor(root)),
                    expanded: expanded,
                    onToggle: onToggle,
                    onOpen: onOpen,
                  ),
        ],
      ),
    );
  }
}

/// A parent's header and, when open, its block.
class _Parent extends StatelessWidget {
  const _Parent({
    required this.node,
    required this.depth,
    required this.expanded,
    required this.onToggle,
    required this.onOpen,
    this.leading,
  });

  final AccessResource node;

  /// 0 for a root; children inside a block are 1, 2…
  final int depth;
  final Widget? leading;
  final Set<String> expanded;
  final ValueChanged<AccessResource> onToggle;
  final ValueChanged<AccessResource> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final open = expanded.contains(node.id);
    final duration = UmoMotion.reduced(context)
        ? Duration.zero
        : UmoMotion.expand;
    // Rows in the block line up with the root's name (64), 16 more a level.
    final inset = 64.0 + 16 * depth;

    final header = _MenuRow(
      title: node.name,
      leading: leading,
      inset: depth == 0 ? 16 : 64.0 + 16 * (depth - 1),
      minHeight: depth == 0 ? 56 : 52,
      expanded: open,
      onTap: () => onToggle(node),
    );

    final block = ColoredBox(
      key: const ValueKey(true),
      color: _blockFill,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _divider,
          _MenuRow(
            title: l10n.permAllOf(node.name),
            color: UmoColors.primaryPressed,
            inset: inset,
            onTap: () => onOpen(node),
          ),
          for (final child in node.children) ...[
            _divider,
            if (child.isLeaf)
              _MenuRow(
                title: child.name,
                inset: inset,
                onTap: () => onOpen(child),
              )
            else
              _Parent(
                node: child,
                depth: depth + 1,
                expanded: expanded,
                onToggle: onToggle,
                onOpen: onOpen,
              ),
          ],
        ],
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        AnimatedSize(
          duration: duration,
          curve: UmoMotion.ease,
          alignment: Alignment.topCenter,
          child: open
              ? block
              : const SizedBox(key: ValueKey(false), width: double.infinity),
        ),
      ],
    );
  }
}

/// A menu row (.row): the name 17/22 500 from [inset] (wrapping between
/// words), padding 10 10 10, gap 12, then the chevron, or for a parent
/// ([expanded] non-null) expand_more 22 #71717A turning 180° and the
/// expanded state for screen readers.
class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.title,
    required this.inset,
    required this.onTap,
    this.leading,
    this.minHeight = 52,
    this.color = UmoColors.text,
    this.expanded,
  });

  final String title;
  final double inset;
  final VoidCallback onTap;
  final Widget? leading;
  final double minHeight;
  final Color color;
  final bool? expanded;

  @override
  Widget build(BuildContext context) {
    final expanded = this.expanded;
    final duration = UmoMotion.reduced(context)
        ? Duration.zero
        : UmoMotion.expand;
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      haptic: expanded == null ? UmoHaptic.none : UmoHaptic.selection,
      expanded: expanded,
      semanticLabel: title,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Padding(
          padding: EdgeInsets.fromLTRB(inset, 10, 10, 10),
          child: Row(
            spacing: 12,
            children: [
              ?leading,
              Expanded(
                child: WholeWordsText(
                  title,
                  style: UmoType.bodyStrong.copyWith(color: color),
                ),
              ),
              if (expanded == null)
                const UmoChevron()
              else
                ExcludeSemantics(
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
            ],
          ),
        ),
      ),
    );
  }
}

/// Six rows with tiles while the catalog loads (hint-placeholder-count 6).
class MenuStructureSkeleton extends StatelessWidget {
  const MenuStructureSkeleton({super.key, required this.label});

  final String label;

  static const _widths = [0.42, 0.30, 0.50, 0.36, 0.46, 0.56];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: UmoCard(
          child: DividedRows(
            children: [
              for (final width in _widths)
                SizedBox(
                  height: 56,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    child: Row(
                      spacing: 12,
                      children: [
                        const Skeleton(width: 36, height: 36, radius: 10),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: width,
                              child: const Skeleton(height: 14),
                            ),
                          ),
                        ),
                      ],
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
