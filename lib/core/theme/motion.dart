import 'package:flutter/widgets.dart';

/// Timing and curves from Canvas 9 (Motion spec).
abstract final class UmoMotion {
  static const press = Duration(milliseconds: 100);

  /// Press release, colour, fill and selection changes.
  static const select = Duration(milliseconds: 150);
  static const fadeOut = Duration(milliseconds: 90);
  static const expand = Duration(milliseconds: 200);
  static const close = Duration(milliseconds: 250);
  static const push = Duration(milliseconds: 300);
  static const sheetOpen = Duration(milliseconds: 350);

  /// A full-screen form rises over the tab bar ([ease]) and slides back
  /// down ([easeIn]); Reduce Motion cross-fades in [reducedFade].
  static const formOpen = Duration(milliseconds: 350);
  static const formClose = Duration(milliseconds: 250);
  static const onboardingStep = Duration(milliseconds: 380);
  static const checkDraw = Duration(milliseconds: 400);
  static const splash = Duration(milliseconds: 900);
  static const skeletonPulse = Duration(milliseconds: 1200);
  static const toastHold = Duration(milliseconds: 2800);

  /// The Reduce Motion replacement for every slide, spring and shake.
  static const reducedFade = Duration(milliseconds: 150);

  /// Toast and alert fades (in and out).
  static const toastFade = Duration(milliseconds: 200);
  static const toastRise = 12.0;

  /// Sheet scrim fade-in (the sheet itself rises in [sheetOpen]).
  static const scrimIn = Duration(milliseconds: 250);

  /// Tab switch: the old screen fades out, the new one fades in rising.
  static const tabOut = Duration(milliseconds: 75);
  static const tabIn = Duration(milliseconds: 150);
  static const tabRise = 6.0;

  /// Figures change: old numbers leave upwards, new ones arrive from below.
  static const figureOut = Duration(milliseconds: 100);
  static const figureIn = Duration(milliseconds: 150);
  static const figureShift = 4.0;

  /// Rows fading in after a load, and figures changing one after another.
  static const stagger = Duration(milliseconds: 30);
  static const staggerMax = 6;
  static const rowRise = 6.0;

  /// Count badges: 1 → 1.15 → 1.
  static const badgePop = Duration(milliseconds: 250);
  static const shake = Duration(milliseconds: 380);
  static const shakeCurve = Cubic(0.36, 0.07, 0.19, 0.97);

  static const ease = Cubic(0.2, 0.8, 0.2, 1);
  static const easeIn = Cubic(0.4, 0, 1, 1);

  /// Splash, welcome, passcode dots and badge pops only.
  static const spring = Cubic(0.2, 1.35, 0.4, 1);

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration of(BuildContext context, Duration normal) =>
      reduced(context) ? reducedFade : normal;
}
