import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/whole_words_text.dart';

/// The segmented control (.seg: "No / Yes", "Weigh it / Count portions
/// left"): 40 pt, radius 12, the #E4E4E7 track ([trackColor]), padding 3,
/// equal segments 2 pt apart; the white radius 9 thumb with its soft shadow
/// slides in 150 ms (Reduce Motion: it moves at once); labels 15/20 500
/// #52525B, the chosen one 600 #09090B. Labels wrap between words at large
/// sizes (a word too wide for its segment shrinks to fit) and the control
/// grows. A radio group for screen readers.
///
/// Canvas 8's plan form adds [errorSegments] (a 7 pt #B91C1C dot 5 pt after
/// the label, read "{label}, has errors") and [compact] (44 pt, 14 pt
/// tabular labels on one line, for four parts; at the accessibility sizes
/// the same buttons sit in a 2 × 2 grid and wrap between words).
class UmoSegmentedControl<T> extends StatelessWidget {
  const UmoSegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.trackColor = UmoColors.hairline,
    this.width,
    this.semanticLabel,
    this.errorSegments = const {},
    this.compact = false,
    this.segmentSemanticLabels,
    this.minHeight,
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

  /// Segments drawn with the red error dot.
  final Set<T> errorSegments;
  final bool compact;

  /// What a segment reads instead of its label ("Features, 2").
  final Map<T, String>? segmentSemanticLabels;

  /// Overrides the track's minimum height (40, or 44 when [compact]).
  final double? minHeight;

  static const _gap = 2.0;
  static const _thumbShadow = [
    BoxShadow(color: Color(0x1A09090B), offset: Offset(0, 1), blurRadius: 3),
    BoxShadow(color: Color(0x0F09090B), spreadRadius: 0.5),
  ];

  @override
  Widget build(BuildContext context) {
    if (compact ||
        errorSegments.isNotEmpty ||
        segmentSemanticLabels != null ||
        minHeight != null) {
      return _CompactSegmented<T>(owner: this);
    }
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

/// [UmoSegmentedControl] with [UmoSegmentedControl.compact],
/// [UmoSegmentedControl.errorSegments] or per-segment screen-reader labels.
class _CompactSegmented<T> extends StatelessWidget {
  const _CompactSegmented({required this.owner});

  final UmoSegmentedControl<T> owner;

  @override
  Widget build(BuildContext context) {
    final segments = owner.segments;
    final value = owner.value;
    final errorSegments = owner.errorSegments;
    final compact = owner.compact;
    final segmentSemanticLabels = owner.segmentSemanticLabels;
    final trackColor = owner.trackColor;
    final width = owner.width;
    final semanticLabel = owner.semanticLabel;
    final minHeight = owner.minHeight;
    const gap = UmoSegmentedControl._gap;
    final reduced = UmoMotion.reduced(context);
    final index = segments.indexWhere((s) => s.$1 == value);
    final n = segments.length;
    final grid = compact && n > 3 && umoLargeText(context);
    final l10n = context.l10n;

    Widget cell(int i) {
      final (item, label) = segments[i];
      final chosen = i == index;
      final error = errorSegments.contains(item);
      final style = UmoType.meta.copyWith(
        fontSize: compact ? 14 : null,
        height: compact ? 20 / 14 : null,
        fontWeight: chosen ? FontWeight.w600 : FontWeight.w500,
        color: chosen ? UmoColors.text : UmoColors.textSecondary,
        fontFeatures: compact ? const [FontFeature.tabularFigures()] : null,
      );
      final Widget text = compact && !grid
          ? Text(label, maxLines: 1, softWrap: false, style: style)
          : WholeWordsText(label, textAlign: TextAlign.center, style: style);
      final Widget content = errorSegments.isEmpty
          ? text
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: text),
                AnimatedSwitcher(
                  duration: reduced ? Duration.zero : UmoMotion.select,
                  child: error
                      ? const Padding(
                          key: ValueKey(true),
                          padding: EdgeInsets.only(left: 5),
                          child: _ErrorDot(),
                        )
                      : const SizedBox.shrink(key: ValueKey(false)),
                ),
              ],
            );
      return ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: minHeight != null ? minHeight - 6 : (compact ? 38 : 34),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 2 : 6,
            vertical: 4,
          ),
          child: Center(
            // One line in a row of four: a label never cuts, it shrinks.
            child: compact && !grid
                ? FittedBox(fit: BoxFit.scaleDown, child: content)
                : content,
          ),
        ),
      );
    }

    Widget hit(int i, Widget child) {
      final (item, label) = segments[i];
      final chosen = i == index;
      final onChanged = owner.onChanged;
      final tap = onChanged == null || chosen
          ? null
          : () => owner._pick(onChanged, item);
      final name = segmentSemanticLabels?[item] ?? label;
      return Semantics(
        inMutuallyExclusiveGroup: true,
        checked: chosen,
        button: true,
        label: errorSegments.contains(item)
            ? l10n.staffPlanPartHasErrors(name)
            : name,
        onTap: tap,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: tap,
          child: child,
        ),
      );
    }

    final decoration = BoxDecoration(
      color: trackColor,
      borderRadius: BorderRadius.circular(UmoRadius.control),
    );

    final Widget control;
    if (grid) {
      // At the accessibility sizes four parts sit two by two; the chosen
      // button fills white in place of the sliding thumb. The labels lay a
      // row out and the buttons behind them fill its height (no intrinsic
      // sizing: the labels measure their words).
      Widget pair(int i, Widget Function(int i) build) => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: [
          Expanded(child: build(i)),
          Expanded(child: i + 1 < n ? build(i + 1) : const SizedBox.shrink()),
        ],
      );
      control = Container(
        width: width,
        padding: const EdgeInsets.all(3),
        decoration: decoration,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: gap,
          children: [
            for (var i = 0; i < n; i += 2)
              Stack(
                children: [
                  Positioned.fill(
                    child: pair(
                      i,
                      (i) => hit(
                        i,
                        AnimatedContainer(
                          duration: reduced ? Duration.zero : UmoMotion.select,
                          curve: UmoMotion.ease,
                          decoration: BoxDecoration(
                            color: i == index
                                ? UmoColors.surface
                                : UmoColors.surface.withValues(alpha: 0),
                            borderRadius: BorderRadius.circular(9),
                            boxShadow: i == index
                                ? UmoSegmentedControl._thumbShadow
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                  IgnorePointer(
                    child: ExcludeSemantics(
                      child: Row(
                        spacing: gap,
                        children: [
                          Expanded(child: cell(i)),
                          Expanded(
                            child: i + 1 < n
                                ? cell(i + 1)
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      );
    } else {
      final labels = Row(
        spacing: gap,
        children: [
          for (var i = 0; i < n; i++) Expanded(child: hit(i, cell(i))),
        ],
      );
      control = Container(
        width: width,
        constraints: BoxConstraints(
          minHeight: minHeight ?? (compact ? 44 : 40),
        ),
        padding: const EdgeInsets.all(3),
        decoration: decoration,
        child: Stack(
          children: [
            if (index >= 0)
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = (constraints.maxWidth - gap * (n - 1)) / n;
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
                          boxShadow: UmoSegmentedControl._thumbShadow,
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
    }

    return Semantics(
      container: true,
      label: semanticLabel,
      explicitChildNodes: true,
      child: control,
    );
  }
}

/// The 7 pt #B91C1C error dot (.edot).
class _ErrorDot extends StatelessWidget {
  const _ErrorDot();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: UmoColors.danger,
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
      child: SizedBox.square(dimension: 7),
    );
  }
}
