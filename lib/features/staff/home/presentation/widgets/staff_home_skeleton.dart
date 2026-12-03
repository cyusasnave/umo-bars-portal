import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/staff/home/presentation/widgets/home_rows.dart';

/// Staff Home's first load in the real shapes: the 2×2 figures, then 3
/// attention rows, 5 status rows, 3 customer rows and 4 payment rows under
/// their section titles. One status node, "Loading figures".
class StaffHomeSkeleton extends StatelessWidget {
  const StaffHomeSkeleton({super.key, this.tiles = 4});

  /// 3 for support staff (no Businesses figure).
  final int tiles;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      label: context.l10n.homeLoadingA11y,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 28,
        children: [
          UmoCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              spacing: 6,
              children: [
                for (var i = 0; i < tiles; i += 2)
                  Row(
                    spacing: 4,
                    children: [
                      const Expanded(child: _FigureBone()),
                      Expanded(
                        child: i + 1 < tiles
                            ? const _FigureBone()
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const _SectionBone(rows: 3, height: 60, tile: true),
          const _SectionBone(rows: 5, height: 54),
          const _SectionBone(rows: 3, height: 68, avatar: true),
          const _SectionBone(rows: 4, height: 68),
        ],
      ),
    );
  }
}

class _FigureBone extends StatelessWidget {
  const _FigureBone();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Skeleton(width: 96, height: 14),
          Skeleton(width: 56, height: 22),
          Skeleton(width: 80, height: 12),
        ],
      ),
    );
  }
}

class _SectionBone extends StatelessWidget {
  const _SectionBone({
    required this.rows,
    required this.height,
    this.tile = false,
    this.avatar = false,
  });

  final int rows;
  final double height;
  final bool tile;
  final bool avatar;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        const Padding(
          padding: EdgeInsetsDirectional.only(start: 4),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Skeleton(width: 160, height: 22),
          ),
        ),
        StaffRowsCard(
          children: [
            for (var i = 0; i < rows; i++)
              SizedBox(
                height: height,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                  child: Row(
                    spacing: 12,
                    children: [
                      if (tile)
                        const Skeleton(width: 36, height: 36, radius: 11),
                      if (avatar)
                        const Skeleton(width: 40, height: 40, radius: 20),
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: FractionallySizedBox(
                            widthFactor: const [0.6, 0.45, 0.55, 0.5, 0.4][i],
                            child: const Skeleton(height: 14),
                          ),
                        ),
                      ),
                      const Skeleton(width: 28, height: 14),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
