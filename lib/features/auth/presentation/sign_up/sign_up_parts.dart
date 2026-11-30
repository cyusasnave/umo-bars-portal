import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/guidance_line.dart';

/// Live phone guidance under the field: grey while typing, green once the
/// number looks right (the board's phoneHint / hintColor).
class SignUpPhoneHint extends StatelessWidget {
  const SignUpPhoneHint(this.text, {super.key, this.valid = false});

  final String text;
  final bool valid;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          text,
          style: AuthType.help.copyWith(
            color: valid ? AuthColors.ruleMet : AuthColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// The centred passcode screens: title block (replays the step slide when
/// [titleKey] changes), then [child] 24 pt below, centred in the space above
/// the step bars and scrolling at large text sizes.
class SignUpPasscodeLayout extends StatelessWidget {
  const SignUpPasscodeLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.titleKey,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Object titleKey;
  final Widget child;

  /// Kept clear at both ends; equal, so the centre doesn't move.
  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // The board centres between the content top and 32 pt above the screen
    // bottom. AuthScaffold already keeps the step bars + the safe bottom free,
    // so the difference goes on top instead.
    final reserved = 18 + math.max(media.padding.bottom, 16.0);
    final top = math.max(0.0, reserved - 32) + _gap;
    const bottom = _gap;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, top, 24, bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(0, constraints.maxHeight - top - bottom),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 24,
              children: [
                StepEnter(
                  key: ValueKey(titleKey),
                  child: AuthIntro(
                    title: title,
                    subtitle: subtitle,
                    centered: true,
                  ),
                ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What went wrong and Try again, in place of the keypad: the white "No
/// internet connection." card when offline, otherwise the red "Not saved
/// yet." card from the Error states board. [onSignOut] adds the way out once
/// the user is signed in (the configuration load failed).
class SignUpRetryCard extends StatelessWidget {
  const SignUpRetryCard({
    super.key,
    required this.offline,
    required this.lead,
    required this.body,
    required this.onRetry,
    this.loading = false,
    this.onSignOut,
  });

  final bool offline;
  final String lead;
  final String body;
  final VoidCallback onRetry;

  /// Try again is running: the button spins and ignores taps.
  final bool loading;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (offline)
          AuthBanner(icon: Symbols.wifi_off_rounded, lead: lead, body: body)
        else
          AuthBanner(
            icon: Symbols.error_rounded,
            lead: lead,
            body: body,
            tone: AuthBannerTone.danger,
          ),
        AuthButton(
          label: context.l10n.tryAgain,
          loading: loading,
          onPressed: onRetry,
        ),
        if (onSignOut != null)
          AuthTextButton(
            label: context.l10n.authSignOut,
            fontSize: 17,
            fontWeight: FontWeight.w600,
            onPressed: onSignOut,
          ),
      ],
    );
  }
}
