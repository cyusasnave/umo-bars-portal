import 'package:flutter/widgets.dart';

/// Folds iOS Reduce Motion into [MediaQueryData.disableAnimations] (Flutter
/// sets that flag only for Android's "Remove animations"), so
/// `UmoMotion.reduced` covers both and follows the setting live.
class ReduceMotionScope extends StatefulWidget {
  const ReduceMotionScope({super.key, required this.child});

  final Widget child;

  @override
  State<ReduceMotionScope> createState() => _ReduceMotionScopeState();
}

class _ReduceMotionScopeState extends State<ReduceMotionScope>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // MediaQueryData has no reduceMotion field, so MediaQuery.fromView does not
  // rebuild when only that flag changes.
  @override
  void didChangeAccessibilityFeatures() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final data = MediaQuery.of(context);
    final reduceMotion = View.of(context)
        .platformDispatcher
        .accessibilityFeatures
        .reduceMotion;
    // Always the same tree, so toggling the setting keeps the app's state.
    return MediaQuery(
      data: data.copyWith(
        disableAnimations: data.disableAnimations || reduceMotion,
      ),
      child: widget.child,
    );
  }
}
