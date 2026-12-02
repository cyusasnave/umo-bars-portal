import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';

/// A count and what it counts, as a grey pill (Canvas 4 product details,
/// "Can still be sold as": "**61** Shot"): 32 pt, radius 16, #F4F4F5,
/// padding 0 12, 15/20 tabular, the count 600 and 4 pt before [name]. Grows
/// at the largest text sizes, wrapping between words. One node for screen
/// readers: "61 Shot".
class CountPill extends StatelessWidget {
  const CountPill({super.key, required this.count, required this.name});

  /// Already formatted ("61", "1,200").
  final String count;
  final String name;

  @override
  Widget build(BuildContext context) {
    final style = UmoType.body.copyWith(
      fontSize: 15,
      height: 20 / 15,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      container: true,
      label: '$count $name',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 32),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: UmoColors.tile,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: 4,
          children: [
            Text(
              count,
              softWrap: false,
              style: style.copyWith(fontWeight: FontWeight.w600),
            ),
            Flexible(child: Text(name, style: style)),
          ],
        ),
      ),
    );
  }
}

/// [CountPill]s wrapped 6 pt apart both ways.
class CountPillWrap extends StatelessWidget {
  const CountPillWrap({super.key, required this.pills});

  final List<CountPill> pills;

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 6, runSpacing: 6, children: pills);
  }
}
