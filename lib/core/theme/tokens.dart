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
  static const placeholder = Color(0xFF5E6E84);
  static const skeleton = Color(0xFFE4E4E7);

  // Action
  static const primary = Color(0xFF2563EB);
  static const primaryPressed = Color(0xFF1D4ED8);
  static const primarySubtle = Color(0xFFEFF6FF);
  static const onPrimary = Color(0xFFFFFFFF);
  static const disabledFill = Color(0xFFE4E4E7);
  static const disabledText = Color(0xFF52525B);

  // Feedback (strong / subtle)
  static const danger = Color(0xFFB91C1C);
  static const dangerSubtle = Color(0xFFFEF2F2);
  static const success = Color(0xFF166534);
  static const successSubtle = Color(0xFFECFDF3);
  static const warning = Color(0xFF92400E);
  static const warningSubtle = Color(0xFFFFFBEB);

  // Brand moments only (splash, welcome, icon)
  static const brandBlue = Color(0xFF3751B2);
  static const brandGold = Color(0xFFEFBE35);

  // Chrome
  static const tabInactive = Color(0xFF64748B);
  static const scrim = Color(0x66090909);
  static const toast = Color(0xFF09090B);
}

abstract final class UmoRadius {
  static const card = 20.0;
  static const sheet = 28.0;
  static const button = 16.0;
  static const field = 16.0;
  static const search = 12.0;
  static const tile = 10.0;
  static const chip = 11.0;
}

abstract final class UmoSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;

  /// Screen side margin and the gap between a section title and its card.
  static const gutter = 16.0;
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
}
