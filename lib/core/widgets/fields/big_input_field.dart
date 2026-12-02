import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';

/// The palette of the field widgets: the nearest [AuthPaletteScope], else
/// the app's zinc look ([AuthPalette.app]), so in-app forms (the client
/// form sheet) need no scope. The router puts every auth route under
/// [AuthPalette.auth], and `AuthScaffold` sets its own palette.
AuthPalette fieldPaletteOf(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<AuthPaletteScope>()?.palette ??
    AuthPalette.app;

enum FieldStyle {
  /// The onboarding field (auth, the M3 client form).
  glass,

  /// The Canvas 4 in-app field (.fld): white, a 1 pt
  /// [UmoColors.controlBorder] ring, 2 pt blue while focused, 2 pt red with
  /// a red label on error (also while focused); a #71717A leading icon.
  solid,
}

/// The canvas "onboarding field": 56 pt, radius 16, 30% white with a 1 pt
/// #64748B border; focus only raises the fill to 85% (no ring); [hasError]
/// gives a 2 pt red border and red icon and label. The label sits inside and
/// floats up on focus or once filled. Tapping anywhere on it focuses it.
/// [FieldStyle.solid] is the Canvas 4 look.
class BigInputField extends StatefulWidget {
  const BigInputField({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.icon,
    this.placeholder,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.obscurable = false,
    this.hasError = false,
    this.showValidTick = false,
    this.trailing,
    this.tabularFigures = false,
    this.maxLength,
    this.autofocus = false,
    this.enabled = true,
    this.readOnly = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.style = FieldStyle.glass,
    this.suffix,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// 20 pt leading icon (single fields only, per the canvas).
  final IconData? icon;

  /// Shown only while focused and empty, e.g. "0788 123 456".
  final String? placeholder;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;

  /// Hides the text and adds the 48 pt show/hide eye.
  final bool obscurable;
  final bool hasError;

  /// Filled green check_circle at the trailing edge.
  final bool showValidTick;

  /// Custom trailing action (gets the 4 pt right padding).
  final Widget? trailing;
  final bool tabularFigures;
  final int? maxLength;
  final bool autofocus;
  final bool enabled;
  final bool readOnly;
  final bool autocorrect;
  final bool enableSuggestions;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onEditingComplete;
  final FieldStyle style;

  /// A unit after the value ("g", "ml"): 15 pt #52525B.
  final String? suffix;

  @override
  State<BigInputField> createState() => _BigInputFieldState();
}

class _BigInputFieldState extends State<BigInputField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  bool _obscured = true;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_rebuild);
    _controller.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(BigInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus)?.removeListener(_rebuild);
      _focus.addListener(_rebuild);
    }
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(_rebuild);
      _controller.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_rebuild);
    _controller.removeListener(_rebuild);
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final solid = widget.style == FieldStyle.solid;
    final palette = solid ? AuthPalette.app : fieldPaletteOf(context);
    final focused = _focus.hasFocus;
    final filled = _controller.text.isNotEmpty;
    final floated = focused || filled;
    final error = widget.hasError;
    final tone = error ? AuthColors.danger : palette.fieldBorder;
    final iconTone = solid ? UmoColors.textTertiary : tone;
    final labelColor = error ? AuthColors.danger : palette.textSecondary;
    final hasAction = widget.obscurable || widget.trailing != null;
    final large = AuthType.largeText(context);
    final valueStyle = AuthType.fieldValue.copyWith(
      color: palette.text,
      fontFeatures: widget.tabularFigures
          ? const [FontFeature.tabularFigures()]
          : null,
    );

    // The large-text board stops the value at 34 pt and the label at 23 pt.
    final input = MediaQuery.withClampedTextScaling(
      maxScaleFactor: 2,
      child: TextField(
        controller: _controller,
        focusNode: _focus,
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        autofocus: widget.autofocus,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        autofillHints: widget.enabled ? widget.autofillHints : null,
        inputFormatters: [
          if (widget.maxLength != null)
            LengthLimitingTextInputFormatter(widget.maxLength),
          ...?widget.inputFormatters,
        ],
        textCapitalization: widget.textCapitalization,
        obscureText: widget.obscurable && _obscured,
        autocorrect: widget.obscurable ? false : widget.autocorrect,
        enableSuggestions: widget.obscurable ? false : widget.enableSuggestions,
        style: valueStyle,
        cursorColor: AuthColors.primary,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        onEditingComplete: widget.onEditingComplete,
        scrollPadding: FormScrollScope.paddingOf(context),
        decoration: InputDecoration.collapsed(
          hintText: focused && !filled ? widget.placeholder : null,
          hintStyle: AuthType.placeholder.copyWith(color: palette.placeholder),
        ),
      ),
    );

    final labelStyle =
        (floated ? AuthType.labelFloating : AuthType.labelResting).copyWith(
          color: labelColor,
        );
    final label = ExcludeSemantics(
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 23 / 12,
        child: AnimatedDefaultTextStyle(
          duration: AuthMotion.field,
          curve: UmoMotion.ease,
          style: large
              ? AuthType.labelFloating.copyWith(color: labelColor)
              : labelStyle,
          // Canvas 4 labels wrap at the largest sizes instead of ending in
          // an ellipsis.
          maxLines: solid && large ? null : 1,
          overflow: solid && large ? TextOverflow.clip : TextOverflow.ellipsis,
          child: Text(widget.label),
        ),
      ),
    );

    final body = large
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [label, input],
            ),
          )
        : SizedBox(
            height: 56,
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: AuthMotion.field,
                  curve: UmoMotion.ease,
                  left: 0,
                  right: 0,
                  top: floated ? 8 : 17,
                  child: label,
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 8,
                  height: 24,
                  child: input,
                ),
              ],
            ),
          );

    final trailing =
        widget.trailing ??
        (widget.obscurable
            ? _EyeButton(
                obscured: _obscured,
                onTap: () => setState(() => _obscured = !_obscured),
              )
            : widget.showValidTick
            ? const Padding(
                padding: EdgeInsets.only(left: 10),
                child: Icon(
                  Symbols.check_circle_rounded,
                  fill: 1,
                  size: 22,
                  color: AuthColors.validTick,
                ),
              )
            : null);

    final content = Row(
      children: [
        Expanded(
          child: MergeSemantics(
            child: Semantics(
              label: widget.label,
              child: Row(
                children: [
                  if (widget.icon != null) ...[
                    SizedBox(
                      width: 20,
                      child: TweenAnimationBuilder<Color?>(
                        duration: AuthMotion.field,
                        tween: ColorTween(end: iconTone),
                        builder: (context, color, _) =>
                            Icon(widget.icon, size: 20, color: color),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(child: body),
                  if (widget.suffix case final suffix?) ...[
                    const SizedBox(width: 10),
                    MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 2,
                      child: Text(suffix, style: UmoType.meta),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        ?trailing,
      ],
    );

    // Only the icon, label and text merge into the field's node; the eye
    // stays its own button. The field handles screen-reader taps itself.
    if (solid) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: widget.enabled ? _focus.requestFocus : null,
        child: SolidFieldFrame(
          focused: focused,
          hasError: error,
          minHeight: 56,
          padding: EdgeInsets.only(left: 16, right: hasAction ? 4 : 16),
          child: content,
        ),
      );
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: widget.enabled ? _focus.requestFocus : null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: focused ? AuthColors.fieldFillFocused : AuthColors.fieldFill,
          borderRadius: BorderRadius.circular(16),
        ),
        child: AnimatedContainer(
          duration: AuthMotion.field,
          constraints: const BoxConstraints(minHeight: 56),
          padding: EdgeInsets.only(left: 16, right: hasAction ? 4 : 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tone, width: error ? 2 : 1),
          ),
          child: content,
        ),
      ),
    );
  }
}

/// The white box of every Canvas 4 field (.fld, .mfld, .pick, .area): radius
/// [radius], a 1 pt [UmoColors.controlBorder] ring, 2 pt #2563EB while
/// [focused], 2 pt #B91C1C on [hasError] (also while focused), 150 ms. The
/// ring is drawn over the content, so the text never moves.
class SolidFieldFrame extends StatelessWidget {
  const SolidFieldFrame({
    super.key,
    required this.child,
    this.focused = false,
    this.hasError = false,
    this.minHeight = 56,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.radius = UmoRadius.field,
    this.fill = UmoColors.surface,
  });

  final Widget child;
  final bool focused;
  final bool hasError;
  final double minHeight;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    final (color, width) = hasError
        ? (UmoColors.danger, 2.0)
        : focused
        ? (UmoColors.primary, 2.0)
        : (UmoColors.controlBorder, 1.0);
    final shape = BorderRadius.circular(radius);
    return AnimatedContainer(
      duration: UmoMotion.reduced(context) ? Duration.zero : AuthMotion.field,
      curve: UmoMotion.ease,
      constraints: BoxConstraints(minHeight: minHeight),
      padding: padding,
      decoration: BoxDecoration(color: fill, borderRadius: shape),
      foregroundDecoration: BoxDecoration(
        borderRadius: shape,
        border: Border.all(color: color, width: width),
      ),
      child: child,
    );
  }
}

class _EyeButton extends StatelessWidget {
  const _EyeButton({required this.obscured, required this.onTap});

  final bool obscured;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Pressable(
      onTap: onTap,
      haptic: UmoHaptic.selection,
      semanticLabel: obscured ? l10n.authShowPassword : l10n.authHidePassword,
      child: SizedBox.square(
        dimension: 48,
        child: Icon(
          obscured
              ? Symbols.visibility_rounded
              : Symbols.visibility_off_rounded,
          size: 22,
          color: fieldPaletteOf(context).textSecondary,
        ),
      ),
    );
  }
}
