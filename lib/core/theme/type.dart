import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';

/// Text styles from the canvases. Letter spacing is em × size, as Flutter wants px.
abstract final class UmoType {
  static const _family = 'Inter';
  static const _tabular = [FontFeature.tabularFigures()];

  static TextStyle _s(
    double size,
    double line, {
    FontWeight weight = FontWeight.w400,
    double em = 0,
    Color color = UmoColors.text,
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

  static final display = _s(44, 46, weight: FontWeight.w700, em: -0.03);
  static final largeTitle = _s(34, 41, weight: FontWeight.w700, em: -0.022);
  static final sectionTitle = _s(26, 32, weight: FontWeight.w600, em: -0.02);
  static final greeting = _s(28, 34, em: -0.02);
  static final cardTitle = _s(20, 25, weight: FontWeight.w600);
  static final screenTitle = _s(19, 24, weight: FontWeight.w600, em: -0.01);
  static final body = _s(17, 22);
  static final bodyStrong = _s(17, 22, weight: FontWeight.w500);
  static final bodyParagraph = _s(17, 24);
  static final amount = _s(17, 22, weight: FontWeight.w600, tabular: true);
  static final meta = _s(15, 20, color: UmoColors.textSecondary);
  static final metaTabular = _s(15, 20, color: UmoColors.textSecondary, tabular: true);
  static final figureLabel = _s(15, 20, color: UmoColors.textTertiary);
  static final figureValue = _s(20, 26, weight: FontWeight.w500, tabular: true);
  static final heroAmount = _s(34, 41, weight: FontWeight.w700, tabular: true);
  static final quickActionTitle = _s(16, 21, weight: FontWeight.w500);
  static final quickActionSub = _s(15, 20, color: UmoColors.primary);
  static final sectionHeader = _s(13, 18, weight: FontWeight.w600, color: UmoColors.textSecondary);
  static final caption = _s(12, 16, color: UmoColors.textTertiary);
  static final chip = _s(12, 22, weight: FontWeight.w600);
  static final button = _s(17, 22, weight: FontWeight.w600);
  static final period = _s(17, 22, weight: FontWeight.w600, color: UmoColors.primary, tabular: true);
  static final tab = _s(12, 14, weight: FontWeight.w500, color: UmoColors.tabInactive);
}
