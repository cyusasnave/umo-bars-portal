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

  /// A details screen's title (product, purchase): 30/36 700.
  static final detailTitle = _s(30, 36, weight: FontWeight.w700, em: -0.022);
  static final sectionTitle = _s(26, 32, weight: FontWeight.w600, em: -0.02);
  static final greeting = _s(28, 34, em: -0.02);
  static final cardTitle = _s(20, 25, weight: FontWeight.w600);

  /// "Today’s sales": the card title with the board's tighter tracking.
  static final salesCardTitle = _s(20, 25, weight: FontWeight.w600, em: -0.02);
  static final sheetTitle = cardTitle;

  /// Header-less (passcode) sheet title.
  static final keypadTitle = _s(22, 28, weight: FontWeight.w700, em: -0.02);
  static final screenTitle = _s(19, 24, weight: FontWeight.w600, em: -0.01);
  static final body = _s(17, 22);
  static final bodyStrong = _s(17, 22, weight: FontWeight.w500);
  static final bodySemibold = _s(17, 22, weight: FontWeight.w600);
  static final bodyParagraph = _s(17, 24);
  static final amount = _s(17, 22, weight: FontWeight.w600, tabular: true);
  static final meta = _s(15, 20, color: UmoColors.textSecondary);
  static final metaTabular = _s(
    15,
    20,
    color: UmoColors.textSecondary,
    tabular: true,
  );

  /// Trailing row value ("English", "1.0.0 (12)").
  static final rowValue = _s(
    15,
    20,
    color: UmoColors.textSecondary,
    tabular: true,
  );

  /// Blue trailing action word ("Switch").
  static final rowAction = _s(
    15,
    20,
    weight: FontWeight.w500,
    color: UmoColors.primary,
  );
  static final figureLabel = _s(15, 20, color: UmoColors.textTertiary);
  static final figureValue = _s(20, 26, weight: FontWeight.w500, tabular: true);
  static final heroAmount = _s(34, 41, weight: FontWeight.w700, tabular: true);

  /// The amount hero field's figure (.hfld input) and its currency.
  static final heroInput = _s(
    36,
    48,
    weight: FontWeight.w700,
    em: -0.02,
    tabular: true,
  );
  static final heroInputCurrency = _s(
    22,
    28,
    weight: FontWeight.w600,
    color: UmoColors.textSecondary,
  );

  /// Breakdown sheet total.
  static final breakdownTotal = _s(
    28,
    34,
    weight: FontWeight.w700,
    em: -0.02,
    tabular: true,
  );
  static final quickActionTitle = _s(16, 21, weight: FontWeight.w500);
  static final quickActionSub = _s(15, 20, color: UmoColors.primary);
  static final sectionHeader = _s(
    13,
    18,
    weight: FontWeight.w600,
    color: UmoColors.textSecondary,
  );

  /// Sheet block header drawn in capitals ("CUSTOM RANGE").
  static final sectionHeaderCaps = _s(
    12,
    18,
    weight: FontWeight.w600,
    em: 0.06,
    color: UmoColors.textSecondary,
  );
  static final caption = _s(12, 16, color: UmoColors.textTertiary);

  /// Form section subtitles, selection-card hints and items lines: 14/19.
  static final hint = _s(14, 19, color: UmoColors.textSecondary);

  /// A flagged card's server message (15/21 #7F1D1D).
  static final errorCard = _s(
    15,
    21,
    color: UmoColors.errorCardText,
    tabular: true,
  );

  /// "Loading more", stock codes.
  static final footnote = _s(
    13,
    18,
    color: UmoColors.textSecondary,
    tabular: true,
  );
  static final chip = _s(12, 16, weight: FontWeight.w600);
  static final button = _s(17, 22, weight: FontWeight.w600);
  static final compactButton = _s(15, 20, weight: FontWeight.w600);

  /// Text link (".tlink"): 15/20 600 blue.
  static final link = _s(
    15,
    20,
    weight: FontWeight.w600,
    color: UmoColors.primary,
  );
  static final period = _s(
    17,
    22,
    weight: FontWeight.w600,
    color: UmoColors.primary,
    tabular: true,
  );

  /// Home's business switcher.
  static final switcher = _s(
    15,
    20,
    weight: FontWeight.w500,
    color: UmoColors.primary,
  );
  static final tab = _s(
    12,
    14,
    weight: FontWeight.w500,
    color: UmoColors.tabInactive,
  );

  static final presetLabel = _s(16, 21, weight: FontWeight.w600);
  static final presetSpan = _s(
    13,
    18,
    color: UmoColors.textSecondary,
    tabular: true,
  );

  /// Date wheel cells: the centre row, ±1 and ±2 (36 pt rows).
  static final wheelCentre = _s(21, 36, tabular: true);
  static final wheelNear = _s(
    19,
    36,
    color: UmoColors.textTertiary,
    tabular: true,
  );
  static final wheelFar = _s(17, 36, color: UmoColors.chevron, tabular: true);

  /// Server initials in a 36 pt neutral circle.
  static final avatarInitials = _s(
    13,
    16,
    weight: FontWeight.w700,
    em: 0.02,
    color: UmoColors.tileIcon,
  );

  static final alertTitle = _s(17, 22, weight: FontWeight.w600);
  static final alertBody = _s(13, 18, color: UmoColors.textSecondary);

  static final notice = _s(15, 20);
  static final noticeLead = _s(15, 20, weight: FontWeight.w600);
  static final toast = _s(
    15,
    20,
    weight: FontWeight.w500,
    color: UmoColors.onPrimary,
    tabular: true,
  );
}
