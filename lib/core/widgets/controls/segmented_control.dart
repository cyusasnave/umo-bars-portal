import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/whole_words_text.dart';

/// The segmented control (.seg: "No / Yes", "Weigh it / Count portions
/// left"): 40 pt, radius 12, the #E4E4E7 track ([trackColor]), padding 3,
/// equal segments 2 pt apart; the white radius 9 thumb with its soft shadow
/// slides in 150 ms (Reduce Motion: it moves at once); labels 15/20 500
/// #52525B, the chosen one 600 #09090B. Labels wrap between words at large
/// sizes (a word too wide for its segment shrinks to fit) and the control
/// grows. A radio group for screen readers.
class UmoSegmentedControl<T> extends StatelessWidget {
  const UmoSegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.trackColor = UmoColors.hairline,
    this.width,
    this.semanticLabel,
  });

  final List<(T, String)> segments;

  /// Null leaves every segment unchosen.
  final T? value;
  final ValueChanged<T>? onChanged;
  final Color trackColor;

  /// 132 for No / Yes; null fills the width it is given.
  final double? width;

  /// The group's name ("Update unit cost for Primus 72 cl").
  final String? semanticLabel;

  static const _gap = 2.0;
  static const _thumbShadow = [
    BoxShadow(color: Color(0x1A09090B), offset: Offset(0, 1), blurRadius: 3),
    BoxShadow(color: Color(0x0F09090B), spreadRadius: 0.5),
  ];

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    final index = segments.indexWhere((s) => s.$1 == value);
    final n = segments.length;
    final onChanged = this.onChanged;

    final labels = Row(
      spacing: _gap,
      children: [
        for (final (i, (segment, label)) in segments.indexed)
          Expanded(
            child: Semantics(
              inMutuallyExclusiveGroup: true,
              checked: i == index,
              button: true,
              label: label,
              onTap: onChanged == null || i == index
                  ? null
                  : () => _pick(onChanged, segment),
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onChanged == null || i == index
                    ? null
                    : () => _pick(onChanged, segment),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 34),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    child: Center(
                      child: WholeWordsText(
                        label,
                        textAlign: TextAlign.center,
                        style: UmoType.meta.copyWith(
                          fontWeight: i == index
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: i == index
                              ? UmoColors.text
                              : UmoColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    final control = Container(
      width: width,
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(UmoRadius.control),
      ),
      child: Stack(
        children: [
          if (index >= 0)
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final w = (constraints.maxWidth - _gap * (n - 1)) / n;
                  return AnimatedAlign(
                    duration: reduced ? Duration.zero : UmoMotion.select,
                    curve: UmoMotion.ease,
                    alignment: Alignment(
                      n == 1 ? 0 : -1 + 2 * index / (n - 1),
                      0,
                    ),
                    child: Container(
                      width: w,
                      decoration: BoxDecoration(
                        color: UmoColors.surface,
                        borderRadius: BorderRadius.circular(9),
                        boxShadow: _thumbShadow,
                      ),
                    ),
                  );
                },
              ),
            ),
          labels,
        ],
      ),
    );

    return Semantics(
      container: true,
      label: semanticLabel,
      explicitChildNodes: true,
      child: control,
    );
  }

  void _pick(ValueChanged<T> onChanged, T segment) {
    UmoHaptic.selection.play();
    onChanged(segment);
  }
}
