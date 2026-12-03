import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';
import 'package:umo_bars_portal/features/admin/shared/domain/scope_words.dart';

/// Children sit 28 pt in; every further level adds 12.
double _indent(int depth) => depth == 0 ? 16 : 28 + 12 * (depth - 1);

/// One top-level menu of a role's tree (role details, Canvas 7): the menu
/// and every descendant as rows of one card, each with the green
/// check_circle (READ granted) or the grey cancel, the name (#71717A when it
/// can't open) and the other scopes as chips in the fixed order. View only.
class PermissionTreeCard extends StatelessWidget {
  const PermissionTreeCard({super.key, required this.root});

  final AccessResource root;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    void add(AccessResource node, int depth) {
      rows.add(_TreeRow(node: node, depth: depth));
      for (final child in node.children) {
        add(child, depth + 1);
      }
    }

    add(root, 0);
    return UmoCard(child: DividedRows(children: rows));
  }
}

class _TreeRow extends StatelessWidget {
  const _TreeRow({required this.node, required this.depth});

  final AccessResource node;
  final int depth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final top = depth == 0;
    final open = node.canOpen;
    final chips = [
      for (final code in chipScopeCodes(node)) scopeWord(l10n, code),
    ];
    final name = open
        ? l10n.roleCanOpenA11y(node.name)
        : l10n.roleCantOpenA11y(node.name);
    final label = chips.isEmpty
        ? name
        : '$name, ${l10n.roleAlsoA11y(chips.join(', '))}';

    return Semantics(
      container: true,
      label: label,
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsets.fromLTRB(_indent(depth), 12, 16, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            // Centred on the name's first line at every text size.
            SizedBox(
              height: MediaQuery.textScalerOf(context).scale(22),
              child: Icon(
                open ? Symbols.check_circle_rounded : Symbols.cancel_rounded,
                fill: 1,
                size: top ? 22 : 20,
                color: open ? UmoColors.glyphGreen : UmoColors.chevron,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Text(
                    node.name,
                    style: UmoType.body.copyWith(
                      fontWeight: top ? FontWeight.w600 : FontWeight.w400,
                      color: open ? UmoColors.text : UmoColors.textTertiary,
                    ),
                  ),
                  if (chips.isNotEmpty)
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final chip in chips)
                          StatusChip(label: chip, tone: ChipTone.muted),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Role details' loading state: 4 cards of a top row and two child rows,
/// under one "Loading" node.
class PermissionTreeSkeleton extends StatelessWidget {
  const PermissionTreeSkeleton({super.key, this.cards = 4, this.gap = 14});

  final int cards;
  final double gap;

  static const _widths = [0.46, 0.62, 0.38, 0.54];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.listLoadingA11y,
      liveRegion: true,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            for (var i = 0; i < cards; i++)
              UmoCard(
                child: DividedRows(
                  children: [
                    _row(0, _widths[i % _widths.length]),
                    _row(1, _widths[(i + 1) % _widths.length]),
                    _row(1, _widths[(i + 2) % _widths.length]),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(int depth, double width) {
    final glyph = depth == 0 ? 22.0 : 20.0;
    return Padding(
      padding: EdgeInsets.fromLTRB(_indent(depth), 12, 16, 12),
      child: Row(
        spacing: 10,
        children: [
          Skeleton(width: glyph, height: glyph, radius: glyph / 2),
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
    );
  }
}
