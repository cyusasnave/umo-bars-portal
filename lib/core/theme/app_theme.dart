import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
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
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      },
    ),
  );
}
