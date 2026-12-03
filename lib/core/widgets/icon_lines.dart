import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';

/// One line of [IconLines].
typedef IconLine = ({IconData icon, String text, bool tabular});

/// Meta lines with a glyph each (Canvas 8 ".cmeta" customer rows, ".vmeta"
/// version rows): a 16 pt #71717A glyph, 6 pt, then 14/19 #3F3F46 text
/// that wraps (tabular when [IconLine.tabular]), the glyph on the first
/// line; lines [spacing] apart. Decorative for screen readers: the row
/// reads them in its own label.
class IconLines extends StatelessWidget {
  const IconLines({super.key, required this.lines, this.spacing = 3});

  final List<IconLine> lines;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    // The glyph keeps the text's line height so it sits on the first line.
    final lineHeight = MediaQuery.textScalerOf(context).scale(19);
    return ExcludeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing,
        children: [
          for (final line in lines)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                SizedBox(
                  height: lineHeight,
                  child: Center(
                    child: Icon(
                      line.icon,
                      size: 16,
                      color: UmoColors.textTertiary,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    line.text,
                    style: line.tabular ? _tabular : _text,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

final _text = UmoType.hint.copyWith(color: UmoColors.tileIcon);
final _tabular = _text.copyWith(
  fontFeatures: const [FontFeature.tabularFigures()],
);
