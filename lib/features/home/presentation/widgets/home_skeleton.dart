import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/figures.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';

/// Home's first load and business switch: the sales card's shape, then one
/// section title over a 136 pt block. A status region "Loading figures".
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    const gridRow = Row(
      spacing: 16,
      children: [
        Expanded(child: Skeleton(height: 38)),
        Expanded(child: Skeleton(height: 38)),
      ],
    );
    return Semantics(
      container: true,
      liveRegion: true,
      label: context.l10n.homeLoadingA11y,
      excludeSemantics: true,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 32,
        children: [
          UmoCard(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Skeleton(width: 140, height: 18),
                ),
                DashedDivider(indent: 0),
                Column(spacing: 18, children: [gridRow, gridRow]),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              Padding(
                padding: EdgeInsetsDirectional.only(start: 4),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Skeleton(width: 180, height: 22),
                ),
              ),
              Skeleton(height: 136, radius: 20),
            ],
          ),
        ],
      ),
    );
  }
}
