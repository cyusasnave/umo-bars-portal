import 'package:flutter/widgets.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';

/// A list row that fades and closes its height in 250 ms (ease-in) once
/// [leaving] turns true, then stays closed; Reduce Motion closes at once
/// (Canvas 9 list remove, after a delete).
class LeavingRow extends StatefulWidget {
  const LeavingRow({super.key, required this.leaving, required this.child});

  final bool leaving;
  final Widget child;

  @override
  State<LeavingRow> createState() => _LeavingRowState();
}

class _LeavingRowState extends State<LeavingRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _leave = AnimationController(
    vsync: this,
    duration: UmoMotion.close,
    value: 1,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _leave,
    curve: UmoMotion.easeIn.flipped,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(LeavingRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (!widget.leaving) {
      _leave.value = 1;
      return;
    }
    if (_leave.status == AnimationStatus.reverse || _leave.value == 0) return;
    if (UmoMotion.reduced(context)) {
      _leave.value = 0;
    } else {
      _leave.reverse();
    }
  }

  @override
  void dispose() {
    _leave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.leaving) return widget.child;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: _curve,
          child: SizeTransition(
            sizeFactor: _curve,
            alignment: Alignment.topCenter,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
