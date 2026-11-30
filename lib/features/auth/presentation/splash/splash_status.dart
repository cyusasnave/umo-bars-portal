import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';

/// The quiet progress under the mark: a white ring, no text on screen.
class SplashProgress extends StatelessWidget {
  const SplashProgress({super.key, required this.visible, required this.label});

  final bool visible;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: UmoMotion.close,
      curve: UmoMotion.ease,
      child: visible
          ? Semantics(
              liveRegion: true,
              label: label,
              child: const Center(
                child: AuthSpinner(
                  size: 28,
                  strokeWidth: 3,
                  color: AuthColors.onPrimary,
                  trackColor: AuthColors.spinnerTrackOnBlue,
                ),
              ),
            )
          : const SizedBox(height: 28),
    );
  }
}

/// The configuration load failed while the router holds the splash (DESIGN
/// rule 5): the card with Try again, and Sign out so nobody is stuck here.
class SplashErrorCard extends StatelessWidget {
  const SplashErrorCard({
    super.key,
    required this.failure,
    required this.onRetry,
    required this.onSignOut,
  });

  final Object failure;
  final VoidCallback onRetry;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final offline = failure is NetworkFailure;
    final message = switch (failure) {
      AuthFailure(:final message) => message,
      _ => null,
    };

    return Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        child: Semantics(
          liveRegion: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              StateCard(
                icon: offline
                    ? Symbols.wifi_off_rounded
                    : Symbols.cloud_off_rounded,
                iconColor: offline ? UmoColors.textSecondary : UmoColors.danger,
                title: offline ? l10n.noConnectionTitle : l10n.splashErrorTitle,
                body: offline
                    ? l10n.authNoConnectionSignInBody
                    : (message ?? l10n.errorBody),
                actionLabel: l10n.tryAgain,
                onAction: onRetry,
              ),
              Center(
                child: AuthTextButton(
                  label: l10n.authSignOut,
                  onPressed: onSignOut,
                  color: AuthColors.onPrimary,
                  fontWeight: FontWeight.w600,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
