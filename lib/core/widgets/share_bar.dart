import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';

/// A line's share of the total: 6 pt, radius 3, #F4F4F5 track and a blue fill
/// (2% at least, so a small share still shows). Decorative; the line's text
/// carries the numbers.
class ShareBar extends StatelessWidget {
  const ShareBar(this.fraction, {super.key, this.color = UmoColors.primary});

  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final f = fraction.isFinite ? fraction.clamp(0.0, 1.0) : 0.0;
    final shown = f <= 0 ? 0.0 : f.clamp(0.02, 1.0);
    return ExcludeSemantics(
      child: Container(
        height: 6,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: UmoColors.tile,
          borderRadius: BorderRadius.circular(UmoRadius.shareBar),
        ),
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: shown,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(UmoRadius.shareBar),
            ),
          ),
        ),
      ),
    );
  }
}
