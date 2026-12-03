import 'package:flutter/painting.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';

/// Canvas 8's own text styles (Main board helmet), kept out of core.
abstract final class StaffType {
  /// `.h2` section titles: 22/28 700, −0.015 em.
  static const sectionTitle = TextStyle(
    fontFamily: 'Inter',
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.015 * 22,
    color: UmoColors.text,
  );

  /// `.fig .v` figure values: 24/30 600, tabular.
  static const figureValue = TextStyle(
    fontFamily: 'Inter',
    fontSize: 24,
    height: 30 / 24,
    fontWeight: FontWeight.w600,
    color: UmoColors.text,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// `.fig .s` figure sub lines: 14/19 #52525B.
  static TextStyle get figureSub => UmoType.hint;
}

/// Needs attention tints (`.atile` / `.cnt`): background and glyph.
abstract final class StaffTints {
  static const danger = (bg: UmoColors.dangerSubtle, fg: UmoColors.danger);
  static const caution = (bg: UmoColors.warningSubtle, fg: UmoColors.warning);
  static const info = (
    bg: UmoColors.primarySubtle,
    fg: UmoColors.profileInitials,
  );
  static const success = (bg: UmoColors.successSubtle, fg: UmoColors.success);

  /// `.apptile`: 40 pt, r12, #EFF6FF / #1D4ED8.
  static const app = info;
}
