import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/brand_background.dart';

/// The canvas `.a-fade`: 0 → 1 in 250 ms (150 ms under Reduce Motion).
class FadeIn extends StatelessWidget {
  const FadeIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: UmoMotion.of(context, UmoMotion.close),
      curve: Curves.ease,
      builder: (context, opacity, child) =>
          Opacity(opacity: opacity, child: child),
      child: child,
    );
  }
}

/// Full-screen result: a 48 pt filled green icon, a 22 pt title and 15 pt
/// body centred on the auth background, with an optional button pinned 34 pt
/// from the bottom ("Unlocked", "Passcode changed", "Password changed").
class AuthResultView extends StatelessWidget {
  const AuthResultView({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.below,
    this.bottom,
  });

  final IconData icon;
  final String title;
  final String? body;

  /// Under the text, 8 pt further down: a progress row or an error card.
  final Widget? below;

  /// Pinned at the bottom, e.g. "Sign in".
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final bottomGap = math.max(34.0, padding.bottom);
    final reserve = bottom != null ? bottomGap + 56 + 16 : padding.bottom + 16;
    final vertical = math.max(padding.top + 16, reserve);

    return Scaffold(
      backgroundColor: AuthColors.page,
      resizeToAvoidBottomInset: false,
      body: BrandBackground(
        child: FadeIn(
          child: Stack(
            children: [
              Positioned.fill(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: vertical,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 12,
                      children: [
                        ExcludeSemantics(
                          child: Icon(
                            icon,
                            fill: 1,
                            size: 48,
                            color: AuthColors.ruleMet,
                          ),
                        ),
                        Semantics(
                          header: true,
                          liveRegion: true,
                          child: Text(
                            title,
                            style: AuthType.sheetTitle,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        if (body != null)
                          Text(
                            body!,
                            style: AuthType.subtitle,
                            textAlign: TextAlign.center,
                          ),
                        if (below != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: below,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (bottom != null)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: bottomGap,
                  child: bottom!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A spinner and a 15 pt grey line ("Opening Kigali Heights Lounge").
class BusyRow extends StatelessWidget {
  const BusyRow(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          const AuthSpinner(),
          Flexible(child: Text(text, style: AuthType.status)),
        ],
      ),
    );
  }
}

/// A grey notice inside a white sheet: wifi_off, a bold lead, then the rest.
/// (The page [AuthBanner] is white, which disappears on a white sheet.)
class SheetNotice extends StatelessWidget {
  const SheetNotice({
    super.key,
    required this.lead,
    this.body,
    this.icon = Symbols.wifi_off_rounded,
  });

  final String lead;
  final String? body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AuthColors.sheetClose,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Icon(icon, size: 20, color: AuthColors.textSecondary),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: lead,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (body != null) TextSpan(text: ' $body'),
                  ],
                ),
                style: AuthType.status.copyWith(color: AuthColors.text),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
