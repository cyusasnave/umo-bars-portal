import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';

/// A form's repeatable lines (variants, portions, promotion items, purchase
/// lines, count and removal entries, open bottles) with Canvas 9's list
/// motion: an added line fades in while its height opens (200 ms ease); a
/// removed one fades while its height closes so the lines below slide up
/// (250 ms ease-in). Reduce Motion adds and drops lines at once. The lines
/// on first build appear without motion.
///
/// [keyOf] identifies a line across rebuilds (give new lines a fresh key).
/// With [inCard] the lines share one white card, a 1 pt hairline above every
/// line but the first, and the card is gone while there are none; otherwise
/// each [itemBuilder] draws its own card and the lines sit [gap] apart.
///
/// A removed line keeps showing what it last drew while it leaves; it
/// ignores touches and screen readers meanwhile. To put the keyboard on a
/// new line's first field, give that field `autofocus: true` when the line
/// is the one just added.
class LineList<T> extends StatefulWidget {
  const LineList({
    super.key,
    required this.items,
    required this.keyOf,
    required this.itemBuilder,
    this.inCard = false,
    this.gap = 10,
  });

  final List<T> items;
  final Object Function(T item) keyOf;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final bool inCard;
  final double gap;

  @override
  State<LineList<T>> createState() => _LineListState<T>();
}

class _Line<T> {
  _Line(this.key, this.item, this.controller)
    : animation = CurvedAnimation(
        parent: controller,
        curve: UmoMotion.ease,
        reverseCurve: UmoMotion.easeIn.flipped,
      );

  final Object key;
  T item;
  final AnimationController controller;
  final CurvedAnimation animation;
  bool leaving = false;
  Widget? drawn;

  void dispose() {
    animation.dispose();
    controller.dispose();
  }
}

class _LineListState<T> extends State<LineList<T>>
    with TickerProviderStateMixin {
  late List<_Line<T>> _lines = [
    for (final item in widget.items)
      _Line(widget.keyOf(item), item, _controller()..value = 1),
  ];

  AnimationController _controller() => AnimationController(
    vsync: this,
    duration: UmoMotion.expand,
    reverseDuration: UmoMotion.close,
  );

  @override
  void didUpdateWidget(LineList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  void _sync() {
    final reduced = UmoMotion.reduced(context);
    final old = _lines;
    final byKey = {for (final line in old) line.key: line};
    final wanted = {for (final item in widget.items) widget.keyOf(item)};

    for (final line in old) {
      if (line.leaving || wanted.contains(line.key)) continue;
      if (reduced) {
        line.controller.value = 0;
      } else {
        line.leaving = true;
        line.controller.reverse().whenCompleteOrCancel(() => _drop(line));
      }
    }

    final next = <_Line<T>>[];
    final placed = <_Line<T>>{};
    var cursor = 0;
    void flushLeavingUntil(_Line<T>? stop) {
      while (cursor < old.length && !identical(old[cursor], stop)) {
        final line = old[cursor++];
        if (line.leaving && placed.add(line)) next.add(line);
      }
      if (cursor < old.length) cursor++;
    }

    for (final item in widget.items) {
      final key = widget.keyOf(item);
      final existing = byKey[key];
      if (existing != null) {
        flushLeavingUntil(existing);
        if (existing.leaving) {
          // Added back while it was leaving.
          existing.leaving = false;
          existing.controller.forward();
        }
        existing.item = item;
        if (placed.add(existing)) next.add(existing);
        continue;
      }
      final line = _Line(key, item, _controller());
      if (reduced) {
        line.controller.value = 1;
      } else {
        line.controller.forward();
      }
      placed.add(line);
      next.add(line);
    }
    flushLeavingUntil(null);
    // Lines dropped at once (Reduce Motion).
    for (final line in old) {
      if (!placed.contains(line)) line.dispose();
    }
    _lines = next;
  }

  void _drop(_Line<T> line) {
    if (!mounted || !line.leaving || !_lines.contains(line)) return;
    setState(() => _lines.remove(line));
    line.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_lines.isEmpty) return const SizedBox(width: double.infinity);
    final children = <Widget>[];
    var index = 0;
    for (final (i, line) in _lines.indexed) {
      final Widget drawn;
      if (line.leaving) {
        drawn = line.drawn ?? const SizedBox(width: double.infinity);
      } else {
        drawn = line.drawn = widget.itemBuilder(context, line.item, index++);
      }
      // The same wrapper at every index, so a line that becomes first keeps
      // its State (a focused field, a stepper being typed in).
      final Widget child = widget.inCard
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ColoredBox(
                  color: UmoColors.hairline,
                  child: SizedBox(height: i > 0 ? 1 : 0),
                ),
                drawn,
              ],
            )
          : Padding(
              padding: EdgeInsets.only(top: i > 0 ? widget.gap : 0),
              child: drawn,
            );
      children.add(
        KeyedSubtree(
          key: ValueKey<Object>(line.key),
          child: IgnorePointer(
            ignoring: line.leaving,
            child: ExcludeSemantics(
              excluding: line.leaving,
              child: SizeFadeTransition(
                animation: line.animation,
                child: child,
              ),
            ),
          ),
        ),
      );
    }
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
    return widget.inCard ? UmoCard(child: column) : column;
  }
}

/// Fades [child] with [animation] while its height opens or closes from
/// [alignment] (and, with [rise], it comes up from [rise] pt lower). Unlike
/// [SizeTransition] it clips only while it moves, so a card's shadow is
/// whole once it has arrived.
class SizeFadeTransition extends StatelessWidget {
  const SizeFadeTransition({
    super.key,
    required this.animation,
    required this.child,
    this.alignment = Alignment.topCenter,
    this.rise = 0,
  });

  final Animation<double> animation;
  final Widget child;
  final Alignment alignment;
  final double rise;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = animation.value.clamp(0.0, 1.0);
        final moving = t < 1;
        Widget shown = Opacity(opacity: t, child: child);
        if (rise > 0) {
          shown = Transform.translate(
            offset: Offset(0, rise * (1 - t)),
            child: shown,
          );
        }
        return ClipRect(
          clipBehavior: moving ? Clip.hardEdge : Clip.none,
          child: _HeightFactor(
            factor: t,
            bottom: alignment.y > 0,
            child: shown,
          ),
        );
      },
    );
  }
}

/// Lays its child out at the full incoming width and takes [factor] of its
/// height, showing the child's top (or, with [bottom], its bottom).
class _HeightFactor extends SingleChildRenderObjectWidget {
  const _HeightFactor({
    required this.factor,
    required this.bottom,
    super.child,
  });

  final double factor;
  final bool bottom;

  @override
  _RenderHeightFactor createRenderObject(BuildContext context) =>
      _RenderHeightFactor(factor, bottom);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderHeightFactor renderObject,
  ) {
    renderObject
      ..factor = factor
      ..bottom = bottom;
  }
}

class _RenderHeightFactor extends RenderShiftedBox {
  _RenderHeightFactor(this._factor, this._bottom) : super(null);

  double _factor;
  set factor(double value) {
    if (value == _factor) return;
    _factor = value;
    markNeedsLayout();
  }

  bool _bottom;
  set bottom(bool value) {
    if (value == _bottom) return;
    _bottom = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(
      constraints.copyWith(minHeight: 0, maxHeight: double.infinity),
      parentUsesSize: true,
    );
    size = constraints.constrain(
      Size(child.size.width, child.size.height * _factor),
    );
    (child.parentData! as BoxParentData).offset = Offset(
      0,
      _bottom ? size.height - child.size.height : 0,
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      (child?.getMinIntrinsicHeight(width) ?? 0) * _factor;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      (child?.getMaxIntrinsicHeight(width) ?? 0) * _factor;
}
