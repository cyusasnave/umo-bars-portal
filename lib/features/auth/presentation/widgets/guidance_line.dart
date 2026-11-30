import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';

enum GuidanceTone {
  /// #475569, no icon unless given.
  hint,

  /// A rule that is met: outlined check_circle, #166534.
  met,

  /// A rule not met yet: radio_button_unchecked, #475569.
  pending,

  /// After submit: 'error' icon, #B91C1C weight 500, announced.
  error,
}

/// The 13 pt helper or error line that sits 8 pt under its field.
class GuidanceLine extends StatelessWidget {
  const GuidanceLine(
    this.text, {
    super.key,
    this.tone = GuidanceTone.hint,
    this.icon,
    this.liveRegion = false,
  });

  /// A password rule row ("Both passwords match").
  const GuidanceLine.rule(this.text, {super.key, required bool met})
    : tone = met ? GuidanceTone.met : GuidanceTone.pending,
      icon = null,
      liveRegion = false;

  const GuidanceLine.error(this.text, {super.key})
    : tone = GuidanceTone.error,
      icon = null,
      liveRegion = true;

  final String text;
  final GuidanceTone tone;
  final IconData? icon;

  /// Announce changes politely (live hints like "Enter 3 more digits.").
  final bool liveRegion;

  @override
  Widget build(BuildContext context) {
    final color = switch (tone) {
      GuidanceTone.met => AuthColors.ruleMet,
      GuidanceTone.error => AuthColors.danger,
      _ => AuthColors.textSecondary,
    };
    final glyph =
        icon ??
        switch (tone) {
          GuidanceTone.met => Symbols.check_circle_rounded,
          GuidanceTone.pending => Symbols.radio_button_unchecked_rounded,
          GuidanceTone.error => Symbols.error_rounded,
          GuidanceTone.hint => null,
        };
    final style = AuthType.help.copyWith(
      color: color,
      fontWeight: tone == GuidanceTone.error ? FontWeight.w500 : null,
    );

    return Semantics(
      liveRegion: liveRegion || tone == GuidanceTone.error,
      container: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            if (glyph != null)
              SizedBox(height: 18, child: Icon(glyph, size: 16, color: color)),
            Expanded(child: Text(text, style: style)),
          ],
        ),
      ),
    );
  }
}

enum AuthBannerTone {
  /// White card, wifi_off: "No internet connection."
  neutral,

  /// #FFFBEB with a #B45309 icon: "This code has expired."
  warning,

  /// #FEF2F2 with a red icon: "Not saved yet."
  danger,
}

/// The rounded notice card: bold lead sentence, then the rest.
class AuthBanner extends StatelessWidget {
  const AuthBanner({
    super.key,
    required this.icon,
    required this.lead,
    this.body,
    this.tone = AuthBannerTone.neutral,
  });

  final IconData icon;
  final String lead;
  final String? body;
  final AuthBannerTone tone;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: switch (tone) {
            AuthBannerTone.neutral => AuthColors.onPrimary,
            AuthBannerTone.warning => AuthColors.warningFill,
            AuthBannerTone.danger => AuthColors.dangerFill,
          },
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Icon(
              icon,
              size: 20,
              color: switch (tone) {
                AuthBannerTone.neutral => AuthColors.textSecondary,
                AuthBannerTone.warning => AuthColors.warningIcon,
                AuthBannerTone.danger => AuthColors.danger,
              },
            ),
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
