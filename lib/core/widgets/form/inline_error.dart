import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/fields/guidance_line.dart';

/// Inline errors and notices slide down 4 pt while fading in (Canvas 9,
/// 150 ms); Reduce Motion only fades. Screen readers get them from the
/// first frame. Key it by its message so a new message comes in again.
class InlineErrorReveal extends StatelessWidget {
  const InlineErrorReveal({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: UmoMotion.select,
      curve: UmoMotion.ease,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        alwaysIncludeSemantics: true,
        child: reduced
            ? child
            : Transform.translate(
                offset: Offset(0, -4 * (1 - t)),
                child: child,
              ),
      ),
    );
  }
}

/// The red ".help.err" line under a field or section ('error' 16 pt,
/// 13/18 500 #B91C1C, padding 0 4), revealed with [InlineErrorReveal].
/// It is announced when it appears unless [announce] is false (after a
/// failed save the screen reader moves to it instead, see `FormErrors`).
/// [anchorKey] lets `FormErrors` find it.
class InlineError extends StatelessWidget {
  const InlineError(
    this.message, {
    super.key,
    this.anchorKey,
    this.announce = true,
  });

  final String message;
  final GlobalKey? anchorKey;
  final bool announce;

  @override
  Widget build(BuildContext context) {
    return InlineErrorReveal(
      key: ValueKey(message),
      child: Semantics(
        key: anchorKey,
        container: true,
        liveRegion: announce,
        label: message,
        child: ExcludeSemantics(child: GuidanceLine.error(message)),
      ),
    );
  }
}
