import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/brand_background.dart';

/// The full-screen state layout of "You're not in a business yet" and
/// "Your account is locked": 40 pt icon, 28 pt title and 17 pt body from
/// 150 pt down, actions pinned 30 pt above the bottom. Scrolls at large text.
class AuthStateLayout extends StatelessWidget {
  const AuthStateLayout({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.children = const [],
    this.actions = const [],
  });

  final IconData icon;
  final String title;
  final String body;

  /// Under the body, 16 pt apart (the "Signed in as" card).
  final List<Widget> children;

  /// A 56 pt button and a 48 pt link, 4 pt apart.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Scaffold(
      backgroundColor: AuthColors.page,
      resizeToAvoidBottomInset: false,
      body: BrandBackground(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  media.padding.top + 96,
                  20,
                  24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Icon(
                        icon,
                        size: 40,
                        color: AuthColors.textSecondary,
                      ),
                    ),
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: AuthType.title,
                        textScaler: AuthType.titleScaler(context),
                      ),
                    ),
                    Text(
                      body,
                      style: AuthType.body.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    ...children,
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                math.max(media.padding.bottom - 4, 16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 4,
                children: actions,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Opening Kigali Heights Lounge": 28 pt spinner over a 17 pt line,
/// centred on the backdrop, while the configuration loads after sign-in.
class ConfigLoadingView extends StatelessWidget {
  const ConfigLoadingView({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AuthColors.page,
        body: BrandBackground(
          child: Center(
            child: Semantics(
              liveRegion: true,
              container: true,
              label: label,
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 16,
                  children: [
                    const AuthSpinner(size: 28, strokeWidth: 3),
                    Text(
                      label,
                      style: AuthType.button,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The configuration load failed after the tokens were saved: say why, offer
/// Try again, and a way out.
class ConfigErrorView extends StatelessWidget {
  const ConfigErrorView({
    super.key,
    required this.error,
    required this.onRetry,
    required this.onSignOut,
  });

  final Object error;
  final VoidCallback onRetry;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final offline = error is NetworkFailure;
    final message = error is AuthFailure
        ? (error as AuthFailure).message
        : null;
    return PopScope(
      canPop: false,
      child: AuthStateLayout(
        icon: offline ? Symbols.wifi_off_rounded : Symbols.error_rounded,
        title: offline ? l10n.noConnectionTitle : l10n.signInOpenFailedTitle,
        body: offline
            ? l10n.authNoConnectionSignInBody
            : message ?? l10n.errorBody,
        actions: [
          AuthButton(label: l10n.tryAgain, onPressed: onRetry),
          AuthTextButton(
            label: l10n.authSignOut,
            fontSize: 17,
            fontWeight: FontWeight.w600,
            onPressed: onSignOut,
          ),
        ],
      ),
    );
  }
}
