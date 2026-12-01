import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';

/// Canvas 3 green chip fill (Paid, Declared); Home's success tile is #ECFDF3.
const _successSoftFill = Color(0xFFF0FDF4);

enum ChipTone {
  /// #F4F4F5 / #52525B ("Client").
  neutral,

  /// #FEF2F2 / #B91C1C ("Out of stock" with `block`).
  danger,

  /// #FFFBEB / #B45309 ("Server").
  warning,

  /// #EFF6FF / #1D4ED8.
  info,

  /// #ECFDF3 / #166534.
  success,

  /// #FFFBEB / #92400E: Canvas 3+ Partially paid, Partially returned,
  /// "2 returned", Earlier day.
  caution,

  /// #F0FDF4 / #166534: Canvas 3+ Paid, Declared.
  successSoft,
}

/// A 22 pt status pill, radius 11, 12/16 600 (13 pt inside stock rows), with
/// an optional 14 pt glyph (padding then 0 8 0 6). One line at the usual
/// sizes; at the accessibility sizes a long label wraps inside the pill.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    this.icon,
    this.tone = ChipTone.neutral,
    this.fontSize = 12,
  });

  final String label;
  final IconData? icon;
  final ChipTone tone;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (tone) {
      ChipTone.neutral => (UmoColors.tile, UmoColors.textSecondary),
      ChipTone.danger => (UmoColors.dangerSubtle, UmoColors.danger),
      ChipTone.warning => (UmoColors.warningSubtle, UmoColors.glyphAmber),
      ChipTone.info => (UmoColors.primarySubtle, UmoColors.primaryPressed),
      ChipTone.success => (UmoColors.successSubtle, UmoColors.success),
      ChipTone.caution => (UmoColors.warningSubtle, UmoColors.warning),
      ChipTone.successSoft => (_successSoftFill, UmoColors.success),
    };
    return Container(
      constraints: const BoxConstraints(minHeight: 22),
      padding: EdgeInsets.fromLTRB(icon == null ? 8 : 6, 2, 8, 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(UmoRadius.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          if (icon != null)
            ExcludeSemantics(child: Icon(icon, size: 14, color: fg)),
          Flexible(
            child: Text(
              label,
              softWrap: umoLargeText(context),
              style: UmoType.chip.copyWith(
                color: fg,
                fontSize: fontSize,
                height: (fontSize + 4) / fontSize,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A selection chip (Canvas 3 ".opt"): 40 pt drawn inside a 48 pt target,
/// radius 20, #F4F4F5, padding 0 14, 15/20 500, an optional 18 pt glyph 6 pt
/// before the label. Selected: #EFF6FF with a 1.5 pt #2563EB inner edge and
/// #1D4ED8 600 text. The colours change in 150 ms; a tap plays the selection
/// haptic. A radio for screen readers: put it in an [OptionChipGroup] (or a
/// radio-group [Semantics]). Long labels wrap rather than clip.
class OptionChip extends StatelessWidget {
  const OptionChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.semanticLabel,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final String? semanticLabel;

  /// The drawn height; the target adds 4 pt above and below.
  static const height = 40.0;
  static const hitSlop = 4.0;

  @override
  Widget build(BuildContext context) {
    final duration = UmoMotion.reduced(context)
        ? Duration.zero
        : UmoMotion.select;
    final fg = selected ? UmoColors.primaryPressed : UmoColors.text;
    final style = UmoType.body.copyWith(
      fontSize: 15,
      height: 20 / 15,
      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      color: fg,
    );
    return Pressable(
      onTap: onTap,
      haptic: UmoHaptic.selection,
      button: false,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      semanticLabel: semanticLabel ?? label,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: hitSlop),
        child: AnimatedContainer(
          duration: duration,
          curve: UmoMotion.ease,
          constraints: const BoxConstraints(minHeight: height),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? UmoColors.primarySubtle : UmoColors.tile,
            borderRadius: BorderRadius.circular(UmoRadius.pill),
          ),
          // In front, so the 1.5 pt edge doesn't pad the label.
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(UmoRadius.pill),
            border: Border.all(
              color: UmoColors.primary.withValues(alpha: selected ? 1 : 0),
              width: 1.5,
              strokeAlign: BorderSide.strokeAlignInside,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              if (icon != null) Icon(icon, size: 18, color: fg),
              Flexible(
                child: AnimatedDefaultTextStyle(
                  duration: duration,
                  style: style,
                  child: Text(label),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One option of an [OptionChipGroup].
typedef ChipOption<T> = ({T value, String label, IconData? icon});

/// A single-choice group (Canvas 3 filter groups): a caps header (min 22 pt,
/// padding 0 4), 10 pt, then the chips wrapped 8 apart. Tapping the chosen
/// chip again clears it when [toggleOff] is on. For screen readers, one
/// radio group named [title] that is also the heading.
class OptionChipGroup<T> extends StatelessWidget {
  const OptionChipGroup({
    super.key,
    required this.title,
    required this.options,
    required this.value,
    required this.onChanged,
    this.toggleOff = true,
  });

  final String title;
  final List<ChipOption<T>> options;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final bool toggleOff;

  @override
  Widget build(BuildContext context) {
    final changed = onChanged;
    return OptionChipSection(
      title: title,
      chips: true,
      headerSemantics: false,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        role: SemanticsRole.radioGroup,
        header: true,
        label: title,
        child: OptionChipWrap(
          children: [
            for (final option in options)
              OptionChip(
                label: option.label,
                icon: option.icon,
                selected: option.value == value,
                onTap: changed == null
                    ? null
                    : () => changed(
                        option.value == value && toggleOff
                            ? null
                            : option.value,
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A filter group's frame: the caps header (12/18 600, 0.06 em, min 22 pt,
/// padding 0 4) and, 10 pt under it, [child] (a picker row, the loading
/// pills or an inline retry). With [chips], [child] is an [OptionChipWrap]:
/// the chips' 48 pt targets reach 4 pt into the gaps above and below while
/// the group lays out at their drawn 40 pt, as the board spaces them.
class OptionChipSection extends StatelessWidget {
  const OptionChipSection({
    super.key,
    required this.title,
    required this.child,
    this.chips = false,
    this.headerSemantics = true,
  });

  final String title;
  final Widget child;
  final bool chips;

  /// False when [child] already names the group as a heading, so the title
  /// isn't read twice.
  final bool headerSemantics;

  @override
  Widget build(BuildContext context) {
    const band = OptionChip.hitSlop;
    return _BottomBand(
      band: chips ? band : 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 22),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: ExcludeSemantics(
                excluding: !headerSemantics,
                child: UmoSectionHeader(
                  title,
                  caps: true,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
              ),
            ),
          ),
          SizedBox(height: chips ? 10 - band : 10),
          child,
        ],
      ),
    );
  }
}

/// [OptionChip]s wrapped 8 pt apart (their 4 pt target bands meet in the
/// gap between rows). Place it in an [OptionChipSection] with `chips: true`.
class OptionChipWrap extends StatelessWidget {
  const OptionChipWrap({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8 - 2 * OptionChip.hitSlop,
      children: children,
    );
  }
}

/// Three pulsing 40 pt pills in place of a group's chips while its options
/// load.
class OptionChipPlaceholders extends StatelessWidget {
  const OptionChipPlaceholders({super.key, this.widths = const [72, 96, 64]});

  final List<double> widths;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final w in widths)
            Skeleton(
              width: w,
              height: OptionChip.height,
              radius: UmoRadius.pill,
            ),
        ],
      ),
    );
  }
}

/// Lays [child] out [band] pt shorter at the bottom and still hit-tests that
/// band, so the last chip row keeps its full target inside the next gap.
class _BottomBand extends SingleChildRenderObjectWidget {
  const _BottomBand({required this.band, required super.child});

  final double band;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBottomBand(band);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderBottomBand renderObject,
  ) {
    renderObject.band = band;
  }
}

class _RenderBottomBand extends RenderProxyBox {
  _RenderBottomBand(this._band);

  double _band;

  set band(double value) {
    if (value == _band) return;
    _band = value;
    markNeedsLayout();
  }

  double _trim(double height) => (height - _band).clamp(0, double.infinity);

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(constraints.loosen(), parentUsesSize: true);
    size = constraints.constrain(
      Size(child.size.width, _trim(child.size.height)),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final childSize = child!.getDryLayout(constraints.loosen());
    return constraints.constrain(
      Size(childSize.width, _trim(childSize.height)),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _trim(super.computeMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _trim(super.computeMaxIntrinsicHeight(width));

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final area = Rect.fromLTRB(0, 0, size.width, size.height + _band);
    if (!area.contains(position)) return false;
    if (hitTestChildren(result, position: position) || hitTestSelf(position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}
