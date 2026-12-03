import 'package:flutter/material.dart';

/// Semantic colours from the approved canvases (direction B). Screens use these,
/// never raw hex values.
abstract final class UmoColors {
  // Page and surfaces
  static const page = Color(0xFFEEF1F9);
  static const pageShapeLight = Color(0xFFF4F6FC);
  static const pageShapeDark = Color(0xFFE8ECF7);
  static const surface = Color(0xFFFFFFFF);
  static const surfacePressed = Color(0xFFF4F4F5);
  static const tile = Color(0xFFF4F4F5);
  static const tileIcon = Color(0xFF3F3F46);

  // Text and lines
  static const text = Color(0xFF09090B);
  static const textSecondary = Color(0xFF52525B);
  static const textTertiary = Color(0xFF71717A);
  static const chevron = Color(0xFFA1A1AA);
  static const hairline = Color(0xFFE4E4E7);
  static const fieldBorder = Color(0xFFA1A1AA);

  /// The solid in-app field's border (Canvas 4 forms): 4.8:1 on white, where
  /// the boards' #A1A1AA [fieldBorder] fails 3:1.
  static const controlBorder = Color(0xFF71717A);
  static const placeholder = Color(0xFF5E6E84);
  static const skeleton = Color(0xFFE4E4E7);

  /// Sheet grabber and greyed (future) wheel cells.
  static const grabber = Color(0xFFD4D4D8);

  /// The 1.5 pt dashed divider inside the sales card.
  static const dashedDivider = Color(0xFFD4D8E3);

  /// The 32 pt disc behind a sheet's close glyph.
  static const closeDisc = Color(0xFFE4E4E7);

  // Action
  static const primary = Color(0xFF2563EB);
  static const primaryPressed = Color(0xFF1D4ED8);
  static const primarySubtle = Color(0xFFEFF6FF);
  static const onPrimary = Color(0xFFFFFFFF);
  static const disabledFill = Color(0xFFE4E4E7);
  static const disabledText = Color(0xFF52525B);

  /// The canvas ring spinner: this track with a [primaryPressed] quarter.
  static const spinnerTrack = Color(0xFFDBEAFE);

  // Feedback (strong / subtle)
  static const danger = Color(0xFFB91C1C);
  static const dangerSubtle = Color(0xFFFEF2F2);
  static const success = Color(0xFF166534);
  static const successSubtle = Color(0xFFECFDF3);
  static const warning = Color(0xFF92400E);
  static const warningSubtle = Color(0xFFFFFBEB);

  /// The amber count badge ("3 pending" on Purchases' Pending tab).
  static const badgeAmber = Color(0xFFFEF3C7);
  static const onBadgeAmber = warning;

  /// A card flagged by the server (insufficient stock): its 1.5 pt ring and
  /// its text.
  static const errorCardRing = Color(0xFFFCA5A5);
  static const errorCardText = Color(0xFF7F1D1D);

  /// The neutral status chip ("Not for sale").
  static const chipMuted = tile;
  static const onChipMuted = tileIcon;

  /// Alert action word ("Sign out" on the Sign out? alert).
  static const destructive = Color(0xFFDC2626);

  /// Out-of-stock count badge.
  static const badgeRed = Color(0xFFEF4444);

  // Glyph tones (icons and chips; the text tones above stay darker)
  static const glyphGreen = Color(0xFF15803D);
  static const glyphAmber = Color(0xFFB45309);

  // Avatars and tiles
  static const profileAvatar = Color(0xFFDBEAFE);
  static const profileInitials = Color(0xFF1D4ED8);
  static const businessTile = Color(0xFF1E2A6E);
  static const businessInitials = brandGold;

  // Brand moments only (splash, welcome, icon)
  static const brandBlue = Color(0xFF3751B2);
  static const brandGold = Color(0xFFEFBE35);

  // Chrome
  static const tabInactive = Color(0xFF64748B);
  static const scrim = Color(0x6609090B);
  static const toast = Color(0xFF09090B);
  static const toastSuccess = Color(0xFF4ADE80);
  static const toastError = Color(0xFFF87171);
}

abstract final class UmoRadius {
  static const card = 20.0;
  static const sheet = 28.0;
  static const button = 16.0;
  static const field = 16.0;
  static const search = 12.0;
  static const tile = 10.0;

  /// Remove buttons, steppers, inline fields and 48 pt tinted buttons.
  static const control = 12.0;
  static const chip = 11.0;

  /// Compact (48 pt) button.
  static const compactButton = 14.0;

  /// The empty-state card's compact button.
  static const emptyButton = 12.0;

  /// Tinted pill action (40 pt "Purchase").
  static const pill = 20.0;
  static const presetTile = 14.0;
  static const rangeCard = 16.0;

  /// Date pill and the wheel's selection band.
  static const datePill = 8.0;
  static const figure = 12.0;
  static const notice = 12.0;
  static const stockTile = 12.0;
  static const alert = 20.0;
  static const toast = 16.0;

  /// Business tile in Settings (36 pt) and the switch sheet (40 pt).
  static const businessTile = 10.0;
  static const businessTileLarge = 11.0;
  static const shareBar = 3.0;
}

abstract final class UmoSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;

  /// Screen side margin.
  static const gutter = 16.0;

  /// Home section title ("Payment methods") to its card.
  static const titleToCard = 14.0;

  /// Settings small header ("Business") to its card.
  static const headerToCard = 8.0;

  /// Between Home sections.
  static const section = 32.0;

  /// Between blocks on a pushed screen (Settings).
  static const pushedBlock = 20.0;

  /// A sheet's bottom margin over the home indicator.
  static const sheetBottom = 34.0;
}

abstract final class UmoShadow {
  static const card = [
    BoxShadow(color: Color(0x0A101828), spreadRadius: 1),
    BoxShadow(color: Color(0x0A101828), offset: Offset(0, 2), blurRadius: 4),
    BoxShadow(color: Color(0x12101828), offset: Offset(0, 8), blurRadius: 24),
  ];
  static const quickAction = [
    BoxShadow(color: Color(0x21101828), offset: Offset(0, 6), blurRadius: 14),
  ];
  static const circleButton = [
    BoxShadow(color: Color(0x1F101828), offset: Offset(0, 3), blurRadius: 10),
  ];
  static const field = [
    BoxShadow(color: Color(0x0A101828), spreadRadius: 1),
    BoxShadow(color: Color(0x12101828), offset: Offset(0, 4), blurRadius: 14),
  ];
  static const tabBar = [
    BoxShadow(color: Color(0x1A0F172A), offset: Offset(0, -0.5)),
    BoxShadow(color: Color(0x0D0F172A), offset: Offset(0, -6), blurRadius: 18),
  ];
  static const sheet = [
    BoxShadow(color: Color(0x1A09090B), offset: Offset(0, -8), blurRadius: 32),
  ];
  static const toast = [
    BoxShadow(color: Color(0x2909090B), offset: Offset(0, 8), blurRadius: 24),
  ];

  /// The raised remove button (.rmbtn: 40 pt r12 #FEF2F2).
  static const removeButton = [
    BoxShadow(color: Color(0x0F101828), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x1A101828), offset: Offset(0, 4), blurRadius: 12),
  ];

  static const alert = [
    BoxShadow(color: Color(0xFFE4E4E7), spreadRadius: 1),
    BoxShadow(color: Color(0x3309090B), offset: Offset(0, 16), blurRadius: 40),
  ];

  /// The floating back button's hairline and soft drop.
  static const backButton = [
    BoxShadow(color: Color(0x2409090B), spreadRadius: 0.5),
    BoxShadow(color: Color(0x1409090B), offset: Offset(0, 4), blurRadius: 14),
  ];

  /// The transfer form's flow dot between From and To (.flowdot).
  static const flowDot = [
    BoxShadow(color: Color(0xFFE4E4E7), spreadRadius: 1),
    BoxShadow(color: Color(0x14101828), offset: Offset(0, 2), blurRadius: 6),
  ];
}
