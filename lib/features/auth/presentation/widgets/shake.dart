import 'package:flutter/widgets.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';

/// Shakes [child] sideways each time [trigger] changes: 0 → -10 → 9 → -6 →
/// 4 → 0 over 380 ms. Nothing moves under Reduce Motion.
class Shake extends StatefulWidget {
  const Shake({super.key, required this.trigger, required this.child});

  final int trigger;
  final Widget child;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AuthMotion.shake,
  );

  static final _offset = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 20),
    TweenSequenceItem(tween: Tween(begin: -10, end: 9), weight: 20),
    TweenSequenceItem(tween: Tween(begin: 9, end: -6), weight: 20),
    TweenSequenceItem(tween: Tween(begin: -6, end: 4), weight: 20),
    TweenSequenceItem(tween: Tween(begin: 4, end: 0), weight: 20),
  ]).chain(CurveTween(curve: AuthMotion.shakeCurve));

  @override
  void didUpdateWidget(Shake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger && !UmoMotion.reduced(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => Transform.translate(
        offset: Offset(_offset.evaluate(_controller), 0),
        child: child,
      ),
    );
  }
}
