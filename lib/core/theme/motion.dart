import 'package:flutter/widgets.dart';

/// Timing and curves from Canvas 9 (Motion spec).
abstract final class UmoMotion {
  static const press = Duration(milliseconds: 100);
  static const select = Duration(milliseconds: 150);
  static const fadeOut = Duration(milliseconds: 90);
  static const expand = Duration(milliseconds: 200);
  static const close = Duration(milliseconds: 250);
  static const push = Duration(milliseconds: 300);
  static const sheetOpen = Duration(milliseconds: 350);
  static const onboardingStep = Duration(milliseconds: 380);
  static const checkDraw = Duration(milliseconds: 400);
  static const splash = Duration(milliseconds: 900);
  static const skeletonPulse = Duration(milliseconds: 1200);
  static const toastHold = Duration(milliseconds: 2800);

  /// The Reduce Motion replacement for every slide, spring and shake.
  static const reducedFade = Duration(milliseconds: 150);

  static const ease = Cubic(0.2, 0.8, 0.2, 1);
  static const easeIn = Cubic(0.4, 0, 1, 1);

  /// Splash, welcome, passcode dots and badge pops only.
  static const spring = Cubic(0.2, 1.35, 0.4, 1);

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration of(BuildContext context, Duration normal) =>
      reduced(context) ? reducedFade : normal;
}
