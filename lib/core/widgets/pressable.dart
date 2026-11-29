import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';

/// Press feedback for every tappable surface (from Kanda, retimed to Canvas 9):
/// scale to 0.97 in 100 ms and an optional pressed fill, haptic on tap.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.97,
    this.color,
    this.pressedColor,
    this.borderRadius,
    this.haptic = UmoHaptic.none,
    this.semanticLabel,
    this.button = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final Color? color;
  final Color? pressedColor;
  final BorderRadius? borderRadius;
  final UmoHaptic haptic;
  final String? semanticLabel;
  final bool button;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool down) {
    if (widget.onTap == null || _down == down) return;
    setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    final fill = _down && widget.pressedColor != null
        ? widget.pressedColor
        : widget.color;
    return Semantics(
      button: widget.button,
      enabled: widget.onTap != null,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap == null
            ? null
            : () {
                widget.haptic.play();
                widget.onTap!();
              },
        child: AnimatedScale(
          scale: _down && !reduced ? widget.scale : 1,
          duration: _down ? UmoMotion.press : UmoMotion.close,
          curve: UmoMotion.ease,
          child: AnimatedContainer(
            duration: UmoMotion.press,
            decoration: fill == null
                ? null
                : BoxDecoration(color: fill, borderRadius: widget.borderRadius),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
