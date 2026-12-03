import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';

/// The transfer form's From and To pickers with the flow dot between them
/// (.flowdot): the pickers sit 20 pt apart (the board's 8 pt gaps around
/// the dot's 4 pt of layout) and the 32 pt dot is centred in that gap,
/// overlapping both by 6 pt, drawn over them.
///
/// The dot is decorative: hidden from screen readers, it takes no taps, and
/// it isn't drawn while either picker is taller than one default row
/// ([defaultRowHeight]: label, value and balance line at the regular size),
/// so long names and the large text sizes never meet it. While From shows
/// an error the board drops the dot: lay From, its error and To out in a
/// plain column (8 pt gaps) instead.
class FlowDotPickers extends StatelessWidget {
  const FlowDotPickers({super.key, required this.from, required this.to});

  final Widget from;
  final Widget to;

  /// A PickerField with a one-line value and its balance line:
  /// 8 + 16 + 2 + 22 + 2 + 18 + 8.
  static const defaultRowHeight = 76.0;

  /// The space between the two pickers.
  static const gap = 20.0;

  @override
  Widget build(BuildContext context) => _FlowPair(from: from, to: to);
}

enum _FlowSlot { from, to, dot }

class _FlowPair
    extends SlottedMultiChildRenderObjectWidget<_FlowSlot, RenderBox> {
  const _FlowPair({required this.from, required this.to});

  final Widget from;
  final Widget to;

  @override
  Iterable<_FlowSlot> get slots => _FlowSlot.values;

  @override
  Widget? childForSlot(_FlowSlot slot) => switch (slot) {
    _FlowSlot.from => from,
    _FlowSlot.to => to,
    _FlowSlot.dot => const FlowDot(),
  };

  @override
  _RenderFlowPair createRenderObject(BuildContext context) => _RenderFlowPair();
}

/// The 32 pt white circle with arrow_downward 18 #52525B, a 1 pt #E4E4E7
/// ring and a soft drop. Excluded from semantics.
class FlowDot extends StatelessWidget {
  const FlowDot({super.key});

  static const size = 32.0;

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: UmoColors.surface,
            shape: BoxShape.circle,
            boxShadow: UmoShadow.flowDot,
          ),
          child: Icon(
            Symbols.arrow_downward_rounded,
            size: 18,
            color: UmoColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _RenderFlowPair extends RenderBox
    with SlottedContainerRenderObjectMixin<_FlowSlot, RenderBox> {
  RenderBox? get _from => childForSlot(_FlowSlot.from);
  RenderBox? get _to => childForSlot(_FlowSlot.to);
  RenderBox? get _dot => childForSlot(_FlowSlot.dot);

  bool _dotShown = false;

  @override
  Iterable<RenderBox> get children => [?_from, ?_to, ?_dot];

  static Offset _offsetOf(RenderBox child) =>
      (child.parentData! as BoxParentData).offset;

  static void _place(RenderBox child, Offset offset) =>
      (child.parentData! as BoxParentData).offset = offset;

  BoxConstraints _rowConstraints(BoxConstraints constraints) => BoxConstraints(
    minWidth: constraints.maxWidth,
    maxWidth: constraints.maxWidth,
  );

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final row = _rowConstraints(constraints);
    final from = _from?.getDryLayout(row).height ?? 0;
    final to = _to?.getDryLayout(row).height ?? 0;
    return constraints.constrain(
      Size(constraints.maxWidth, from + FlowDotPickers.gap + to),
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _from?.getMinIntrinsicWidth(double.infinity) ?? 0,
    _to?.getMinIntrinsicWidth(double.infinity) ?? 0,
  );

  @override
  double computeMaxIntrinsicWidth(double height) => math.max(
    _from?.getMaxIntrinsicWidth(double.infinity) ?? 0,
    _to?.getMaxIntrinsicWidth(double.infinity) ?? 0,
  );

  @override
  double computeMinIntrinsicHeight(double width) =>
      (_from?.getMinIntrinsicHeight(width) ?? 0) +
      FlowDotPickers.gap +
      (_to?.getMinIntrinsicHeight(width) ?? 0);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      (_from?.getMaxIntrinsicHeight(width) ?? 0) +
      FlowDotPickers.gap +
      (_to?.getMaxIntrinsicHeight(width) ?? 0);

  @override
  void performLayout() {
    final row = _rowConstraints(constraints);
    final from = _from;
    final to = _to;
    var fromHeight = 0.0;
    var toHeight = 0.0;
    if (from != null) {
      from.layout(row, parentUsesSize: true);
      _place(from, Offset.zero);
      fromHeight = from.size.height;
    }
    if (to != null) {
      to.layout(row, parentUsesSize: true);
      _place(to, Offset(0, fromHeight + FlowDotPickers.gap));
      toHeight = to.size.height;
    }
    final dot = _dot;
    if (dot != null) {
      dot.layout(const BoxConstraints(), parentUsesSize: true);
      _place(
        dot,
        Offset(
          (constraints.maxWidth - dot.size.width) / 2,
          fromHeight + (FlowDotPickers.gap - dot.size.height) / 2,
        ),
      );
    }
    const limit = FlowDotPickers.defaultRowHeight + 0.5;
    _dotShown = dot != null && fromHeight <= limit && toHeight <= limit;
    size = constraints.constrain(
      Size(constraints.maxWidth, fromHeight + FlowDotPickers.gap + toHeight),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in [?_from, ?_to]) {
      context.paintChild(child, offset + _offsetOf(child));
    }
    final dot = _dot;
    if (_dotShown && dot != null) {
      context.paintChild(dot, offset + _offsetOf(dot));
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in [?_to, ?_from]) {
      final hit = result.addWithPaintOffset(
        offset: _offsetOf(child),
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }
}
