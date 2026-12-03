import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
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

  /// #F4F4F5 / #3F3F46: Canvas 4 "Not for sale", "Other income".
  muted,

  /// #FFFBEB / #92400E, as [caution]: Canvas 4 pending purchases (drafts
  /// from the app).
  pending,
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
      ChipTone.caution ||
      ChipTone.pending => (UmoColors.warningSubtle, UmoColors.warning),
      ChipTone.successSoft => (_successSoftFill, UmoColors.success),
      ChipTone.muted => (UmoColors.chipMuted, UmoColors.onChipMuted),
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

enum OptionChipTone {
  /// Inside a sheet (Canvas 3 filter groups): #F4F4F5, no edge.
  sheet,

  /// On the page (Canvas 4 ".opt"): white with a 1 pt #E4E4E7 ring outside
  /// the 40 pt shape, dropped once selected.
  page,
}

/// A selection chip (Canvas 3 ".opt"): 40 pt drawn inside a 48 pt target,
/// radius 20, padding 0 14, 15/20 500, an optional 18 pt glyph 6 pt before
/// the label. Selected: #EFF6FF with a 1.5 pt #2563EB inner edge and #1D4ED8
/// 600 text. The colours change in 150 ms; a tap plays the selection haptic.
/// A radio for screen readers: put it in an [OptionChipGroup], a
/// [ChipScroller] (or a radio-group [Semantics]). Long labels wrap rather
/// than clip, unless [singleLine].
///
/// [count] follows the label 6 pt later ("Low stock 12": 15/20 500 #71717A
/// tabular, #1D4ED8 when selected) and cross-fades when it changes; the
/// label then reads "Low stock, 12" unless [semanticLabel] says better.
class OptionChip extends StatelessWidget {
  const OptionChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.semanticLabel,
    this.tone = OptionChipTone.sheet,
    this.count,
    this.singleLine = false,
  }) : _action = false,
       _quietWhenSelected = false;

  /// An action drawn as a chip (Camera, Photos, Files; "+ Shot"): a button
  /// for screen readers, never selected.
  const OptionChip.action({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.semanticLabel,
    this.tone = OptionChipTone.page,
    this.singleLine = false,
  }) : selected = false,
       count = null,
       _action = true,
       _quietWhenSelected = false;

  const OptionChip._inScroller({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.icon,
    required this.semanticLabel,
    required this.tone,
    required this.count,
    this._quietWhenSelected = true,
  }) : singleLine = true,
       _action = false;

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final String? semanticLabel;
  final OptionChipTone tone;
  final int? count;

  /// Never wraps (sideways rows, where the chip grows instead).
  final bool singleLine;
  final bool _action;

  /// Tapping the chosen chip of a scroller changes nothing, so no haptic.
  final bool _quietWhenSelected;

  /// The drawn height; the target adds 4 pt above and below.
  static const height = 40.0;
  static const hitSlop = 4.0;

  @override
  Widget build(BuildContext context) {
    final duration = UmoMotion.reduced(context)
        ? Duration.zero
        : UmoMotion.select;
    final on = selected && !_action;
    final page = tone == OptionChipTone.page;
    final fg = on ? UmoColors.primaryPressed : UmoColors.text;
    final style = UmoType.body.copyWith(
      fontSize: 15,
      height: 20 / 15,
      fontWeight: on ? FontWeight.w600 : FontWeight.w500,
      color: fg,
    );
    final count = this.count;
    final labelText = AnimatedDefaultTextStyle(
      duration: duration,
      style: style,
      child: Text(label, softWrap: !singleLine),
    );
    return Pressable(
      onTap: onTap,
      haptic: on && _quietWhenSelected ? UmoHaptic.none : UmoHaptic.selection,
      button: _action,
      checked: _action ? null : on,
      inMutuallyExclusiveGroup: _action ? null : true,
      semanticLabel:
          semanticLabel ??
          (count == null ? label : '$label, ${formatCount(count)}'),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: hitSlop),
        child: AnimatedContainer(
          duration: duration,
          curve: UmoMotion.ease,
          constraints: const BoxConstraints(minHeight: height),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: on
                ? UmoColors.primarySubtle
                : page
                ? UmoColors.surface
                : UmoColors.tile,
            borderRadius: BorderRadius.circular(UmoRadius.pill),
            boxShadow: page
                ? [
                    BoxShadow(
                      color: UmoColors.hairline.withValues(alpha: on ? 0 : 1),
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          // In front, so the 1.5 pt edge doesn't pad the label.
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(UmoRadius.pill),
            border: Border.all(
              color: UmoColors.primary.withValues(alpha: on ? 1 : 0),
              width: 1.5,
              strokeAlign: BorderSide.strokeAlignInside,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              if (icon != null) Icon(icon, size: 18, color: fg),
              if (singleLine) labelText else Flexible(child: labelText),
              if (count != null)
                AnimatedSwitcher(
                  duration: duration,
                  child: Text(
                    formatCount(count),
                    key: ValueKey(count),
                    softWrap: false,
                    style: style.copyWith(
                      fontWeight: FontWeight.w500,
                      color: on
                          ? UmoColors.primaryPressed
                          : UmoColors.textTertiary,
                      fontFeatures: const [FontFeature.tabularFigures()],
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

/// One sideways-scrolling row of page chips (Canvas 4 ".qchips": Products'
/// quick chips, the product form's Category and Bottle size): edge to edge
/// past the 16 pt gutters (place it inside them), padding 2 16, chips 8 apart,
/// no scrollbar. Exactly one chip is chosen; after a pick (and on first
/// show) the chosen chip scrolls fully into view, 16 pt from the edge.
/// Chips never wrap: at the largest text sizes they grow and the row still
/// scrolls.
///
/// [counts] adds each chip's count ("Low stock 12"); a value missing from the
/// map (unknown or failed) shows the label alone, never 0. For screen
/// readers the row is one radio group named [semanticLabel] ("Show"), each
/// chip read as [semanticLabelOf] ("Low stock, 12 products") or "label, n".
///
/// Laid out at the board's 44 pt (40 pt chips + 2 + 2) while each chip keeps
/// its 48 pt target, reaching 2 pt into the gaps above and below.
///
/// Canvas 8: with [onCleared], tapping the chosen chip clears the choice
/// ("Status · optional"); [bleed] sets how far the row reaches past its
/// box on each side (and pads its ends by as much): [cardBleed] inside the
/// plan form's feature cards.
class ChipScroller<T> extends StatefulWidget {
  const ChipScroller({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.counts,
    this.semanticLabel,
    this.semanticLabelOf,
    this.tone = OptionChipTone.page,
    this.onCleared,
    this.bleed = pageBleed,
  });

  /// To the screen edges past the 16 pt gutters.
  static const pageBleed = EdgeInsets.symmetric(horizontal: 16);

  /// To a card's edges past its 16 / 12 pt padding.
  static const cardBleed = EdgeInsets.only(left: 16, right: 12);

  final List<ChipOption<T>> options;
  final T? value;
  final ValueChanged<T>? onChanged;
  final Map<T, int>? counts;
  final String? semanticLabel;
  final String Function(ChipOption<T> option, int? count)? semanticLabelOf;
  final OptionChipTone tone;
  final VoidCallback? onCleared;
  final EdgeInsets bleed;

  @override
  State<ChipScroller<T>> createState() => _ChipScrollerState<T>();
}

class _ChipScrollerState<T> extends State<ChipScroller<T>> {
  final _controller = ScrollController();
  final _keys = <T, GlobalKey>{};

  static const _overhang =
      (OptionChip.hitSlop * 2 + OptionChip.height - 44) / 2;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal(false));
  }

  @override
  void didUpdateWidget(ChipScroller<T> old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal(true));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _reveal(bool animate) {
    if (!mounted || !_controller.hasClients) return;
    final box = _keys[widget.value]?.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached) return;
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport == null) return;
    final position = _controller.position;
    final lead = viewport.getOffsetToReveal(box, 0).offset - widget.bleed.left;
    final trail =
        viewport.getOffsetToReveal(box, 1).offset + widget.bleed.right;
    var target = position.pixels;
    // The leading edge wins when the chip is wider than the viewport.
    if (target < trail) target = trail;
    if (target > lead) target = lead;
    target = target.clamp(position.minScrollExtent, position.maxScrollExtent);
    if ((target - position.pixels).abs() < 0.5) return;
    if (animate && !UmoMotion.reduced(context)) {
      _controller.animateTo(
        target,
        duration: UmoMotion.close,
        curve: UmoMotion.ease,
      );
    } else {
      _controller.jumpTo(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final changed = widget.onChanged;
    final cleared = widget.onCleared;
    final live = {for (final o in widget.options) o.value};
    _keys.removeWhere((value, _) => !live.contains(value));
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.radioGroup,
      label: widget.semanticLabel,
      child: _Overhang(
        horizontal: widget.bleed.left,
        right: widget.bleed.right,
        vertical: _overhang,
        child: SingleChildScrollView(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.only(
            left: widget.bleed.left,
            right: widget.bleed.right,
          ),
          child: Row(
            spacing: 8,
            children: [
              for (final option in widget.options)
                OptionChip._inScroller(
                  key: _keys.putIfAbsent(option.value, GlobalKey.new),
                  label: option.label,
                  icon: option.icon,
                  tone: widget.tone,
                  selected: option.value == widget.value,
                  count: widget.counts?[option.value],
                  semanticLabel: widget.semanticLabelOf?.call(
                    option,
                    widget.counts?[option.value],
                  ),
                  quietWhenSelected: cleared == null,
                  onTap: changed == null
                      ? null
                      : () {
                          if (option.value != widget.value) {
                            changed(option.value);
                          } else {
                            cleared?.call();
                          }
                        },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lays [child] out [horizontal] pt wider on each side ([right] on the right
/// when given) and [vertical] pt
/// taller above and below than the room it is given, reports the given width
/// and the trimmed height, and still paints and hit-tests the whole child
/// (as far as the parents pass taps on).
class _Overhang extends SingleChildRenderObjectWidget {
  const _Overhang({
    required this.horizontal,
    required this.vertical,
    required super.child,
    this.right,
  });

  final double horizontal;
  final double vertical;
  final double? right;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOverhang(horizontal, vertical, right);

  @override
  void updateRenderObject(BuildContext context, _RenderOverhang renderObject) {
    renderObject
      ..horizontal = horizontal
      ..vertical = vertical
      ..right = right;
  }
}

class _RenderOverhang extends RenderShiftedBox {
  _RenderOverhang(this._horizontal, this._vertical, this._right) : super(null);

  double _horizontal;
  double _vertical;
  double? _right;

  double get _sides => _horizontal + (_right ?? _horizontal);

  set right(double? value) {
    if (value == _right) return;
    _right = value;
    markNeedsLayout();
  }

  set horizontal(double value) {
    if (value == _horizontal) return;
    _horizontal = value;
    markNeedsLayout();
  }

  set vertical(double value) {
    if (value == _vertical) return;
    _vertical = value;
    markNeedsLayout();
  }

  BoxConstraints _childConstraints(BoxConstraints constraints) {
    final width = constraints.maxWidth + _sides;
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      maxHeight: constraints.maxHeight + _vertical * 2,
    );
  }

  Size _size(BoxConstraints constraints, Size child) => constraints.constrain(
    Size(
      constraints.maxWidth,
      (child.height - _vertical * 2).clamp(0, double.infinity),
    ),
  );

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(_childConstraints(constraints), parentUsesSize: true);
    (child.parentData! as BoxParentData).offset = Offset(
      -_horizontal,
      -_vertical,
    );
    size = _size(constraints, child.size);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _size(constraints, child!.getDryLayout(_childConstraints(constraints)));

  @override
  double computeMinIntrinsicHeight(double width) =>
      (super.computeMinIntrinsicHeight(width + _sides) - _vertical * 2).clamp(
        0,
        double.infinity,
      );

  @override
  double computeMaxIntrinsicHeight(double width) =>
      (super.computeMaxIntrinsicHeight(width + _sides) - _vertical * 2).clamp(
        0,
        double.infinity,
      );

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final area = Rect.fromLTRB(
      -_horizontal,
      -_vertical,
      size.width + (_right ?? _horizontal),
      size.height + _vertical,
    );
    if (!area.contains(position)) return false;
    if (hitTestChildren(result, position: position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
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
