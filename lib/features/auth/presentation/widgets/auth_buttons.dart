import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';

enum AuthButtonKind {
  /// #2563EB / white; the "disabled" look is white / #475569.
  primary,

  /// Welcome's "Get started": brand gold / #0F172A.
  gold,

  /// "Sign in instead": #EFF6FF / #1D4ED8, 52 pt.
  tinted,
}

/// The 56 pt auth CTA. [enabled] false only changes the look: a non-null
/// [onPressed] still runs (the phone step uses the tap to show its error);
/// pass a null [onPressed] to make it inert. While [loading] it shows the
/// spinner and [loadingLabel], and ignores taps.
class AuthButton extends StatelessWidget {
  const AuthButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.enabled = true,
    this.loading = false,
    this.loadingLabel,
    this.trailingIcon,
    this.kind = AuthButtonKind.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool loading;
  final String? loadingLabel;
  final IconData? trailingIcon;
  final AuthButtonKind kind;

  @override
  Widget build(BuildContext context) {
    final palette = AuthPalette.of(context);
    final active = enabled && onPressed != null;
    final (Color bg, Color fg) = switch (kind) {
      _ when !active && !loading => (
        AuthColors.onPrimary,
        palette.textSecondary,
      ),
      AuthButtonKind.primary => (AuthColors.primary, AuthColors.onPrimary),
      AuthButtonKind.gold => (AuthColors.brandGold, palette.text),
      AuthButtonKind.tinted => (AuthColors.selectedRow, AuthColors.link),
    };
    final text = loading ? (loadingLabel ?? label) : label;
    final onTap = loading ? null : onPressed;

    return Semantics(
      button: true,
      enabled: active,
      label: text,
      onTap: onTap,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        haptic: UmoHaptic.light,
        button: false,
        child: AnimatedContainer(
          duration: UmoMotion.select,
          constraints: BoxConstraints(
            minHeight: kind == AuthButtonKind.tinted ? 52 : 56,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              if (loading)
                AuthSpinner(
                  size: 20,
                  strokeWidth: 2.5,
                  color: fg,
                  trackColor: kind == AuthButtonKind.primary
                      ? AuthColors.spinnerTrackOnBlue
                      : fg.withValues(alpha: 0.25),
                ),
              Flexible(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: AuthType.button.copyWith(color: fg),
                ),
              ),
              if (trailingIcon != null && !loading)
                Icon(trailingIcon, size: 22, color: fg),
            ],
          ),
        ),
      ),
    );
  }
}

/// A 48 pt text button: "Forgot password?", "Resend code", "Use password",
/// "Sign out". A null [onPressed] shows [disabledColor] and ignores taps.
class AuthTextButton extends StatelessWidget {
  const AuthTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AuthColors.link,
    this.disabledColor = AuthColors.textSecondary,
    this.fontSize = 15,
    this.fontWeight = FontWeight.w400,
    this.padding = const EdgeInsets.symmetric(horizontal: 4),
    this.semanticLabel,
    this.tabular = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color disabledColor;
  final double fontSize;
  final FontWeight fontWeight;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Pressable(
      onTap: onPressed,
      haptic: UmoHaptic.selection,
      semanticLabel: semanticLabel ?? label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: Padding(
          padding: padding,
          child: Align(
            widthFactor: 1,
            // Pressable already carries the label.
            child: ExcludeSemantics(
              child: Text(
                label,
                style: AuthType.link.copyWith(
                  fontSize: fontSize,
                  height: (fontSize + 5) / fontSize,
                  fontWeight: fontWeight,
                  color: enabled ? color : disabledColor,
                  fontFeatures: tabular
                      ? const [FontFeature.tabularFigures()]
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The canvas ring spinner: a faint track with one bright quarter, 800 ms a
/// turn (2 s under Reduce Motion).
class AuthSpinner extends StatefulWidget {
  const AuthSpinner({
    super.key,
    this.size = 16,
    this.strokeWidth = 2,
    this.color = AuthColors.link,
    this.trackColor = AuthColors.spinnerTrack,
  });

  /// On a blue button: 20 / 2.5, white on 35% white.
  const AuthSpinner.onBlue({super.key})
    : size = 20,
      strokeWidth = 2.5,
      color = AuthColors.onPrimary,
      trackColor = AuthColors.spinnerTrackOnBlue;

  final double size;
  final double strokeWidth;
  final Color color;
  final Color trackColor;

  @override
  State<AuthSpinner> createState() => _AuthSpinnerState();
}

class _AuthSpinnerState extends State<AuthSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _turn
      ..duration = UmoMotion.reduced(context)
          ? AuthMotion.spinnerTurnReduced
          : AuthMotion.spinnerTurn
      ..repeat();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RotationTransition(
        turns: _turn,
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _RingPainter(
            stroke: widget.strokeWidth,
            color: widget.color,
            track: widget.trackColor,
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.stroke,
    required this.color,
    required this.track,
  });

  final double stroke;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = track);
    canvas.drawArc(
      rect,
      -math.pi * 3 / 4,
      math.pi / 2,
      false,
      paint
        ..color = color
        ..strokeCap = StrokeCap.butt,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.color != color || old.track != track || old.stroke != stroke;
}
