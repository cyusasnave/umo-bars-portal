import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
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
  }) : _rule = false;

  /// A password rule row ("Both passwords match"). Its label gains ", not
  /// yet" until the rule is met, and the change either way is announced.
  const GuidanceLine.rule(this.text, {super.key, required bool met})
    : tone = met ? GuidanceTone.met : GuidanceTone.pending,
      icon = null,
      liveRegion = false,
      _rule = true;

  const GuidanceLine.error(this.text, {super.key})
    : tone = GuidanceTone.error,
      icon = null,
      liveRegion = true,
      _rule = false;

  final String text;
  final GuidanceTone tone;
  final IconData? icon;

  /// Announce changes politely (live hints like "Enter 3 more digits.").
  final bool liveRegion;

  final bool _rule;

  @override
  Widget build(BuildContext context) {
    final palette = fieldPaletteOf(context);
    final color = switch (tone) {
      GuidanceTone.met => AuthColors.ruleMet,
      GuidanceTone.error => AuthColors.danger,
      _ => palette.textSecondary,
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

    final pending = tone == GuidanceTone.pending;
    final line = Semantics(
      liveRegion: liveRegion || tone == GuidanceTone.error,
      container: true,
      label: pending ? context.l10n.authPasswordRuleNotMet(text) : null,
      excludeSemantics: pending,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            if (glyph != null)
              SizedBox(
                height: 18,
                child: Icon(
                  glyph,
                  size: 16,
                  color: color,
                  fill: tone == GuidanceTone.met && palette.filledRuleTick
                      ? 1
                      : null,
                ),
              ),
            Expanded(child: Text(text, style: style)),
          ],
        ),
      ),
    );
    return _rule
        ? _RuleAnnouncer(text: text, met: !pending, child: line)
        : line;
  }
}

/// Speaks a rule row when it turns met or back to not met. A live region
/// would also speak every row as soon as the form opens.
class _RuleAnnouncer extends StatefulWidget {
  const _RuleAnnouncer({
    required this.text,
    required this.met,
    required this.child,
  });

  final String text;
  final bool met;
  final Widget child;

  @override
  State<_RuleAnnouncer> createState() => _RuleAnnouncerState();
}

class _RuleAnnouncerState extends State<_RuleAnnouncer> {
  // Rows that flip in the same frame are spoken as one announcement; separate
  // announcements would cut each other off on iOS.
  static final _pending = <String>[];
  static bool _scheduled = false;

  @override
  void didUpdateWidget(_RuleAnnouncer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.met == widget.met) return;
    _pending.add(
      widget.met
          ? widget.text
          : context.l10n.authPasswordRuleNotMet(widget.text),
    );
    if (_scheduled) return;
    _scheduled = true;
    final view = View.of(context);
    final direction = Directionality.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      final message = _pending.join('. ');
      _pending.clear();
      SemanticsService.sendAnnouncement(view, message, direction);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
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
    final palette = fieldPaletteOf(context);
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
                AuthBannerTone.neutral => palette.textSecondary,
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
                style: AuthType.status.copyWith(color: palette.text),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
