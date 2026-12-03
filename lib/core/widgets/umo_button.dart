import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';

enum UmoButtonKind {
  /// #2563EB / white, pressed #1D4ED8.
  primary,

  /// White / #1D4ED8 with a 1 pt #E4E4E7 edge.
  secondary,

  /// #EFF6FF / #1D4ED8: "Purchase", "All client loans".
  tinted,

  /// #B91C1C / white, pressed #991B1B (".btn.red": "Revert charge").
  destructive,
}

const _destructivePressed = Color(0xFF991B1B);

enum UmoButtonSize {
  /// 56 pt, radius 16, 17 pt, icon 22; fills the width.
  regular,

  /// 48 pt, radius 14, 15 pt, padding 0 20, icon 20; hugs its label
  /// (state cards' "Try again", "All client loans" with expand).
  compact,

  /// 40 pt, radius 20, 15 pt, padding 0 14, icon 18 ("Purchase").
  pill,
}

/// The app button. While [loading] it keeps its size, swaps the label for the
/// ring spinner (plus [loadingLabel] when given) in 150 ms and ignores repeat
/// presses. A null [onPressed] shows the readable disabled state.
class UmoButton extends StatelessWidget {
  const UmoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = UmoButtonKind.primary,
    this.size = UmoButtonSize.regular,
    this.loading = false,
    this.loadingLabel,
    this.icon,
    this.trailingIcon,
    this.expand,
    this.radius,
    this.semanticLabel,
  }) : _bigIcon = false,
       _regularType = false;

  /// The action on a list's empty or no-results card ("Clear search", "Try
  /// last 7 days"): tinted, 48 pt, radius 12, hugging its label. The boards
  /// draw a 44 pt pill; the owner's rules want 48 pt and no full rounding.
  const UmoButton.emptyAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.semanticLabel,
  }) : kind = UmoButtonKind.tinted,
       size = UmoButtonSize.compact,
       loading = false,
       loadingLabel = null,
       icon = null,
       trailingIcon = null,
       expand = false,
       radius = UmoRadius.emptyButton,
       _bigIcon = false,
       _regularType = false;

  /// The 48 pt tinted button with radius 12 that replaces the boards' drawn
  /// capsules (critic 40): empty and no-results cards, Suppliers' "Clear
  /// search", Opening stock's "Back to products". Hugs its label; an
  /// optional [icon] 20 pt, 4 pt before it.
  const UmoButton.compactTinted({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.semanticLabel,
  }) : kind = UmoButtonKind.tinted,
       size = UmoButtonSize.compact,
       loading = false,
       loadingLabel = null,
       trailingIcon = null,
       expand = false,
       radius = UmoRadius.control,
       _bigIcon = false,
       _regularType = false;

  /// The board's ".btn pri" shortened to 48 pt on an empty card (Products'
  /// "Add a product"): radius 16, padding 0 20, 15 pt, the 22 pt [icon]
  /// 8 pt before the label. Hugs its label.
  const UmoButton.compactPrimary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.semanticLabel,
  }) : kind = UmoButtonKind.primary,
       size = UmoButtonSize.compact,
       loading = false,
       loadingLabel = null,
       trailingIcon = null,
       expand = false,
       radius = UmoRadius.button,
       _bigIcon = true,
       _regularType = false;

  /// The 48 pt button with the regular button's 17/22 600 label, radius 16,
  /// 22 pt [icon] and 8 pt gap: staff state cards' "Try again", sheet
  /// actions.
  const UmoButton.short({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = UmoButtonKind.primary,
    this.expand = false,
    this.semanticLabel,
  }) : size = UmoButtonSize.compact,
       loading = false,
       loadingLabel = null,
       trailingIcon = null,
       radius = UmoRadius.button,
       _bigIcon = true,
       _regularType = true;

  /// A 48 pt secondary button with the regular 17 pt label, 22 pt [icon]
  /// and 8 pt gap (Activity logs' "Try again"). Hugs its label.
  const UmoButton.compactSecondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.semanticLabel,
  }) : kind = UmoButtonKind.secondary,
       size = UmoButtonSize.compact,
       loading = false,
       loadingLabel = null,
       trailingIcon = null,
       expand = false,
       radius = UmoRadius.button,
       _bigIcon = false,
       _regularType = true;

  final String label;
  final VoidCallback? onPressed;
  final UmoButtonKind kind;
  final UmoButtonSize size;
  final bool loading;

  /// "Saving": shown next to the spinner while [loading].
  final String? loadingLabel;
  final IconData? icon;
  final IconData? trailingIcon;

  /// Fill the available width. Defaults to true for [UmoButtonSize.regular].
  final bool? expand;

  /// Overrides the size's radius (the empty-state card draws 12).
  final double? radius;
  final String? semanticLabel;

  /// [UmoButton.compactPrimary]: the regular button's 22 pt icon and 8 pt gap
  /// at the compact size.
  final bool _bigIcon;

  /// [UmoButton.compactSecondary]: the regular button's type, icon and gap.
  final bool _regularType;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final disabled = onPressed == null && !loading;
    final (Color bg, Color pressed, Color fg) = switch (kind) {
      _ when disabled => (
        UmoColors.disabledFill,
        UmoColors.disabledFill,
        UmoColors.disabledText,
      ),
      UmoButtonKind.primary => (
        UmoColors.primary,
        UmoColors.primaryPressed,
        UmoColors.onPrimary,
      ),
      UmoButtonKind.secondary => (
        UmoColors.surface,
        UmoColors.surfacePressed,
        UmoColors.primaryPressed,
      ),
      UmoButtonKind.tinted => (
        UmoColors.primarySubtle,
        UmoColors.spinnerTrack,
        UmoColors.primaryPressed,
      ),
      UmoButtonKind.destructive => (
        UmoColors.danger,
        _destructivePressed,
        UmoColors.onPrimary,
      ),
    };
    var (
      double height,
      double r,
      EdgeInsets padding,
      TextStyle style,
      double iconSize,
      double gap,
    ) = switch (size) {
      UmoButtonSize.regular => (
        56.0,
        UmoRadius.button,
        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        UmoType.button,
        22.0,
        8.0,
      ),
      UmoButtonSize.compact => (
        48.0,
        UmoRadius.compactButton,
        const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        UmoType.compactButton,
        20.0,
        4.0,
      ),
      UmoButtonSize.pill => (
        40.0,
        UmoRadius.pill,
        const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        UmoType.compactButton,
        18.0,
        4.0,
      ),
    };
    if (_bigIcon) {
      iconSize = 22;
      gap = 8;
    }
    if (_regularType) {
      style = UmoType.button;
      iconSize = 22;
      gap = 8;
    }
    // The board's paired ".btn"s have no side padding; 8 keeps a wrapped
    // label off the corners while "New purchase" still fits on one line.
    if (size == UmoButtonSize.regular &&
        context.dependOnInheritedWidgetOfExactType<_PairScope>() != null) {
      padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 8);
    }
    final fills = expand ?? size == UmoButtonSize.regular;
    final borderRadius = BorderRadius.circular(radius ?? r);
    final textStyle = style.copyWith(color: fg);
    final reduced = UmoMotion.reduced(context);

    final idle = Row(
      key: const ValueKey('idle'),
      mainAxisSize: MainAxisSize.min,
      spacing: gap,
      children: [
        if (icon != null) Icon(icon, size: iconSize, color: fg),
        Flexible(
          child: Text(label, style: textStyle, textAlign: TextAlign.center),
        ),
        if (trailingIcon != null) Icon(trailingIcon, size: iconSize, color: fg),
      ],
    );
    final busy = Row(
      key: const ValueKey('busy'),
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        kind == UmoButtonKind.primary || kind == UmoButtonKind.destructive
            ? const UmoSpinner.onBlue()
            : UmoSpinner(size: size == UmoButtonSize.regular ? 20 : 16),
        if (loadingLabel != null)
          Flexible(
            child: Text(
              loadingLabel!,
              style: textStyle,
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );

    Widget content = AnimatedSwitcher(
      duration: reduced ? Duration.zero : UmoMotion.select,
      // Keeps the idle label's width while the spinner shows, so the
      // button doesn't change size.
      layoutBuilder: (current, previous) =>
          Stack(alignment: Alignment.center, children: [...previous, ?current]),
      child: loading ? busy : idle,
    );
    if (loading && loadingLabel == null) {
      content = Stack(
        alignment: Alignment.center,
        children: [
          Visibility.maintain(visible: false, child: idle),
          content,
        ],
      );
    }

    final haptic =
        kind == UmoButtonKind.primary || kind == UmoButtonKind.destructive
        ? UmoHaptic.light
        : UmoHaptic.none;
    // Its own node with its own tap: excludeSemantics drops the detector's,
    // and a state card's text must not merge into the button.
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: semanticLabel ?? (loading ? (loadingLabel ?? label) : label),
      onTap: enabled
          ? () {
              haptic.play();
              onPressed!();
            }
          : null,
      excludeSemantics: true,
      child: Pressable(
        onTap: enabled ? onPressed : null,
        haptic: haptic,
        button: false,
        color: bg,
        pressedColor: pressed,
        borderRadius: borderRadius,
        child: Container(
          constraints: BoxConstraints(
            minHeight: height,
            minWidth: math.max(48, height),
          ),
          width: fills ? double.infinity : null,
          padding: padding,
          decoration: kind == UmoButtonKind.secondary && !disabled
              ? BoxDecoration(
                  borderRadius: borderRadius,
                  border: Border.all(color: UmoColors.hairline),
                )
              : null,
          child: Row(
            mainAxisSize: fills ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Flexible(child: content)],
          ),
        ),
      ),
    );
  }
}

/// A 48 pt text button: sheet "Cancel" (17/600 blue), "Forgot passcode?"
/// (17/500). [fontSize] 15 with an [icon] gives the ".tlink" look.
class UmoTextButton extends StatelessWidget {
  const UmoTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = UmoColors.primary,
    this.fontSize = 17,
    this.weight = FontWeight.w600,
    this.icon,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final double fontSize;
  final FontWeight weight;
  final IconData? icon;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final fg = onPressed == null ? UmoColors.disabledText : color;
    return Pressable(
      onTap: onPressed,
      haptic: UmoHaptic.selection,
      semanticLabel: semanticLabel ?? label,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: Padding(
          padding: padding,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              if (icon != null) Icon(icon, size: 20, color: fg),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: UmoType.body.copyWith(
                    fontSize: fontSize,
                    height: (fontSize + 5) / fontSize,
                    fontWeight: weight,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Two buttons side by side in a bottom bar (Canvas 4 details: Edit + New
/// purchase, Preview + Edit; the preview sheet's Share + Print): equal
/// columns 10 pt apart. At the accessibility sizes they stack 10 pt apart
/// with [trailing] (the primary, drawn at the right) on top, so long labels
/// wrap by words instead of squeezing. Side by side, regular [UmoButton]s
/// inside pad 8 at the sides instead of 16 (the board's buttons have none).
/// For a bar with one button, use that button alone.
class ButtonPair extends StatelessWidget {
  const ButtonPair({super.key, required this.leading, required this.trailing});

  final Widget leading;
  final Widget trailing;

  static const gap = 10.0;

  @override
  Widget build(BuildContext context) {
    if (umoLargeText(context)) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: [trailing, leading],
      );
    }
    // Equal heights when one label takes two lines (the board's grid).
    return _PairScope(
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            Expanded(child: leading),
            Expanded(child: trailing),
          ],
        ),
      ),
    );
  }
}

/// Side by side in a [ButtonPair]: regular [UmoButton]s pad 8 at the sides.
class _PairScope extends InheritedWidget {
  const _PairScope({required super.child});

  @override
  bool updateShouldNotify(_PairScope oldWidget) => false;
}

/// The red text action for destructive steps, kept away from frequent ones
/// (Settings "Sign out"): 48 pt, padding 0 16, icon 22, 17/22 500 #B91C1C.
class UmoDestructiveLink extends StatelessWidget {
  const UmoDestructiveLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onPressed,
      haptic: UmoHaptic.light,
      semanticLabel: label,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              if (icon != null) Icon(icon, size: 22, color: UmoColors.danger),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: UmoType.bodyStrong.copyWith(color: UmoColors.danger),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A bare icon action (Canvas 3 ".ibtn", Export): a 44 pt drawing with no
/// fill, [icon] 24 pt blue by default, pressed 0.95, inside a 48 pt target.
/// The glyph sits 12 pt inside the box; the board lines it up with the
/// gutter (margin-right −10 on the 44 pt drawing), so lay the box out 12 pt
/// past the content edge where the row allows it.
class UmoIconButton extends StatelessWidget {
  const UmoIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = UmoColors.primary,
    this.size = 24,
  });

  final IconData icon;

  /// "Export sales".
  final String label;
  final VoidCallback onTap;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.95,
      haptic: UmoHaptic.light,
      semanticLabel: label,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 48,
        child: Center(
          child: Icon(icon, size: size, color: color),
        ),
      ),
    );
  }
}

/// The canvas ring spinner: a faint track with one bright quarter, 800 ms a
/// turn (2 s under Reduce Motion). Default 16 / 2 pt, #DBEAFE with #1D4ED8.
class UmoSpinner extends StatefulWidget {
  const UmoSpinner({
    super.key,
    this.size = 16,
    this.strokeWidth = 2,
    this.color = UmoColors.primaryPressed,
    this.trackColor = UmoColors.spinnerTrack,
  });

  /// On a blue button: 20 / 2.5, white on 35% white.
  const UmoSpinner.onBlue({super.key})
    : size = 20,
      strokeWidth = 2.5,
      color = UmoColors.onPrimary,
      trackColor = const Color(0x59FFFFFF);

  final double size;
  final double strokeWidth;
  final Color color;
  final Color trackColor;

  @override
  State<UmoSpinner> createState() => _UmoSpinnerState();
}

class _UmoSpinnerState extends State<UmoSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _turn
      ..duration = UmoMotion.reduced(context)
          ? const Duration(seconds: 2)
          : const Duration(milliseconds: 800)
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
      paint..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.color != color || old.track != track || old.stroke != stroke;
}
