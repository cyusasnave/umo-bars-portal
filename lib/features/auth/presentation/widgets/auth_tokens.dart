import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';

/// Canvas 1 (auth) colours. The auth boards use a slate palette on a light
/// photo background, unlike the zinc app shell, so they live apart from
/// [UmoColors].
abstract final class AuthColors {
  static const page = Color(0xFFF7F8FA);
  static const text = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF475569);
  static const fieldBorder = Color(0xFF64748B);
  static const fieldFill = Color(0x4DFFFFFF);
  static const fieldFillFocused = Color(0xD9FFFFFF);
  static const placeholder = Color(0xFF556378);
  static const danger = Color(0xFFB91C1C);
  static const validTick = Color(0xFF15803D);
  static const ruleMet = Color(0xFF166534);
  static const link = Color(0xFF1D4ED8);
  static const primary = Color(0xFF2563EB);
  static const onPrimary = Color(0xFFFFFFFF);
  static const stepActive = Color(0xFF1D4ED8);

  /// rgba(15,23,42,0.16) on sign-in, first sign-in and recovery.
  static const stepInactive = Color(0x290F172A);

  /// rgba(15,23,42,0.14) on sign-up and setup.
  static const stepInactiveSoft = Color(0x240F172A);
  static const dotEmpty = Color(0xFF8190A5);
  static const spinnerTrack = Color(0xFFDBEAFE);
  static const spinnerTrackOnBlue = Color(0x59FFFFFF);
  static const codeBoxExpired = Color(0xFFF1F5F9);
  static const warningFill = Color(0xFFFFFBEB);
  static const warningIcon = Color(0xFFB45309);
  static const dangerFill = Color(0xFFFEF2F2);
  static const avatarFill = Color(0xFFDBEAFE);
  static const scrim = Color(0x660F172A);
  static const sheetGrabber = Color(0xFFCBD5E1);
  static const sheetClose = Color(0xFFF1F5F9);
  static const selectedRow = Color(0xFFEFF6FF);
  static const progressTrack = Color(0xFFE2E8F0);

  static const brandBlue = UmoColors.brandBlue;
  static const brandGold = UmoColors.brandGold;
  static const welcomeTile = Color(0xFF1E2A6E);
  static const welcomeSubtitle = Color(0xFFD7DCF0);
}

/// The colours the onboarding widgets take from their surroundings: Canvas
/// 1's slate [auth] look, or the zinc [app] look of the in-app forms built
/// from them (Canvas 2 Change password). Widgets read it with [of]; without
/// an [AuthPaletteScope] they keep the auth look.
@immutable
final class AuthPalette {
  const AuthPalette._({
    required this.inApp,
    required this.text,
    required this.textSecondary,
    required this.fieldBorder,
    required this.placeholder,
    required this.backButtonShadow,
    required this.filledRuleTick,
  });

  static const auth = AuthPalette._(
    inApp: false,
    text: AuthColors.text,
    textSecondary: AuthColors.textSecondary,
    fieldBorder: AuthColors.fieldBorder,
    placeholder: AuthColors.placeholder,
    backButtonShadow: [
      BoxShadow(color: Color(0x240F172A), spreadRadius: 0.5),
      BoxShadow(color: Color(0x140F172A), offset: Offset(0, 4), blurRadius: 14),
    ],
    filledRuleTick: false,
  );

  /// On the page background (UmoPage) with zinc neutrals.
  static const app = AuthPalette._(
    inApp: true,
    text: UmoColors.text,
    textSecondary: UmoColors.textSecondary,
    fieldBorder: UmoColors.textTertiary,
    placeholder: UmoColors.textTertiary,
    backButtonShadow: UmoShadow.backButton,
    filledRuleTick: true,
  );

  final bool inApp;
  final Color text;

  /// Labels, subtitles, the eye and rules not met yet.
  final Color textSecondary;

  /// Field border and leading icon.
  final Color fieldBorder;
  final Color placeholder;
  final List<BoxShadow> backButtonShadow;

  /// A met rule shows a filled check_circle (Canvas 2) instead of the
  /// outlined one (Canvas 1).
  final bool filledRuleTick;

  static AuthPalette of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AuthPaletteScope>()?.palette ??
      auth;
}

class AuthPaletteScope extends InheritedWidget {
  const AuthPaletteScope({
    super.key,
    required this.palette,
    required super.child,
  });

  final AuthPalette palette;

  @override
  bool updateShouldNotify(AuthPaletteScope oldWidget) =>
      palette != oldWidget.palette;
}

abstract final class AuthType {
  static const _family = 'Inter';
  static const _tabular = [FontFeature.tabularFigures()];

  static TextStyle _s(
    double size,
    double line, {
    FontWeight weight = FontWeight.w400,
    double em = 0,
    Color color = AuthColors.text,
    bool tabular = false,
  }) => TextStyle(
    fontFamily: _family,
    fontSize: size,
    height: line / size,
    fontWeight: weight,
    letterSpacing: em * size,
    color: color,
    fontFeatures: tabular ? _tabular : null,
  );

  static final title = _s(28, 34, weight: FontWeight.w700, em: -0.03);
  static final subtitle = _s(15, 20, color: AuthColors.textSecondary);
  static final body = _s(17, 24, color: AuthColors.textSecondary);
  static final fieldValue = _s(17, 24, weight: FontWeight.w500);
  static final labelResting = _s(17, 22, color: AuthColors.textSecondary);
  static final labelFloating = _s(
    12,
    16,
    weight: FontWeight.w600,
    color: AuthColors.textSecondary,
  );
  static final placeholder = _s(17, 24, color: AuthColors.placeholder);
  static final help = _s(13, 18, color: AuthColors.textSecondary);
  static final status = _s(15, 20, color: AuthColors.textSecondary);
  static final link = _s(15, 20, color: AuthColors.link);
  static final button = _s(17, 22, weight: FontWeight.w600);
  static final stepCount = _s(
    13,
    18,
    weight: FontWeight.w600,
    color: AuthColors.textSecondary,
    tabular: true,
  );
  static final codeDigit = _s(26, 32, weight: FontWeight.w700, tabular: true);
  static final keypadDigit = _s(28, 34, weight: FontWeight.w600, tabular: true);
  static final sheetTitle = _s(22, 28, weight: FontWeight.w700, em: -0.02);

  /// The accessibility sizes, where the large-text board switches layouts.
  static bool largeText(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(17) > 17 * 1.35;

  /// For [title]: the large-text board stops it at 44 pt.
  static TextScaler titleScaler(BuildContext context) =>
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 44 / 28);
}

abstract final class AuthMotion {
  /// Field label float, border and icon colour.
  static const field = Duration(milliseconds: 150);

  /// Back button press.
  static const backPress = Duration(milliseconds: 120);
  static const shake = Duration(milliseconds: 380);
  static const shakeCurve = Cubic(0.36, 0.07, 0.19, 0.97);
  static const spinnerTurn = Duration(milliseconds: 800);
  static const spinnerTurnReduced = Duration(seconds: 2);

  /// Pause after the 4th passcode digit before acting on it.
  static const passcodeSettle = Duration(milliseconds: 220);

  /// Blur is applied late so moving between fields never drops the keyboard.
  static const blurDelay = Duration(milliseconds: 180);
}
