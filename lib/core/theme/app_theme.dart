import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';

/// Light only in v1; semantic tokens leave room for dark mode later.
ThemeData buildUmoTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: UmoColors.primary,
    primary: UmoColors.primary,
    surface: UmoColors.surface,
    error: UmoColors.danger,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: UmoColors.page,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    iconTheme: const IconThemeData(opticalSize: 24),
    textTheme: TextTheme(
      displayLarge: UmoType.display,
      headlineLarge: UmoType.largeTitle,
      headlineMedium: UmoType.sectionTitle,
      titleLarge: UmoType.cardTitle,
      titleMedium: UmoType.screenTitle,
      bodyLarge: UmoType.body,
      bodyMedium: UmoType.meta,
      labelLarge: UmoType.button,
      labelSmall: UmoType.caption,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: UmoColors.primary,
      selectionHandleColor: UmoColors.primary,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.iOS: _UmoPageTransitions(
          CupertinoPageTransitionsBuilder(),
        ),
        TargetPlatform.android: _UmoPageTransitions(
          PredictiveBackPageTransitionsBuilder(),
        ),
      },
    ),
  );
}

/// Push and back as [inner] does, or a 150 ms cross-fade under Reduce Motion
/// (Canvas 9). The iOS edge swipe keeps working and slides with the finger.
class _UmoPageTransitions extends PageTransitionsBuilder {
  const _UmoPageTransitions(this.inner);

  final PageTransitionsBuilder inner;

  bool get _cupertino => inner is CupertinoPageTransitionsBuilder;

  // No context here; the route reads these when it is pushed and popped.
  static bool get _platformReduced {
    final features =
        WidgetsBinding.instance.platformDispatcher.accessibilityFeatures;
    return features.reduceMotion || features.disableAnimations;
  }

  @override
  Duration get transitionDuration =>
      _platformReduced ? UmoMotion.reducedFade : inner.transitionDuration;

  @override
  Duration get reverseTransitionDuration => _platformReduced
      ? UmoMotion.reducedFade
      : inner.reverseTransitionDuration;

  // Keeps the page underneath still under Reduce Motion.
  @override
  DelegatedTransitionBuilder? get delegatedTransition {
    final delegated = inner.delegatedTransition;
    if (delegated == null) return null;
    return (context, animation, secondaryAnimation, allowSnapshotting, child) =>
        UmoMotion.reduced(context)
        ? child
        : delegated(
            context,
            animation,
            secondaryAnimation,
            allowSnapshotting,
            child,
          );
  }

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (!UmoMotion.reduced(context)) {
      return inner.buildTransitions(
        route,
        context,
        animation,
        secondaryAnimation,
        child,
      );
    }
    if (!_cupertino) return _ReducedFade(animation: animation, child: child);
    // One tree whether or not a swipe is under way, so the back-gesture
    // detector survives the swipe starting: frozen slide plus the fade, or
    // during the swipe the slide alone.
    final swiping = route.popGestureInProgress;
    return _ReducedFade(
      animation: swiping ? kAlwaysCompleteAnimation : animation,
      child: CupertinoRouteTransitionMixin.buildPageTransitions(
        route,
        context,
        swiping ? animation : kAlwaysCompleteAnimation,
        swiping ? secondaryAnimation : kAlwaysDismissedAnimation,
        child,
      ),
    );
  }
}

class _ReducedFade extends StatefulWidget {
  const _ReducedFade({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  State<_ReducedFade> createState() => _ReducedFadeState();
}

class _ReducedFadeState extends State<_ReducedFade> {
  late CurvedAnimation _opacity = _curve(widget.animation);

  static CurvedAnimation _curve(Animation<double> parent) => CurvedAnimation(
    parent: parent,
    curve: UmoMotion.ease,
    reverseCurve: UmoMotion.easeIn,
  );

  @override
  void didUpdateWidget(_ReducedFade old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation) {
      _opacity.dispose();
      _opacity = _curve(widget.animation);
    }
  }

  @override
  void dispose() {
    _opacity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _opacity, child: widget.child);
}
