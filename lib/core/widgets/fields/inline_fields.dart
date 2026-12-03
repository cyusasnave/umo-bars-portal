import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/number_input.dart';
import 'package:umo_bars_portal/core/widgets/controls/remove_button.dart';
import 'package:umo_bars_portal/core/widgets/fields/money_field.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';

/// The amount in a row (.pfield: variant and portion prices, a purchase
/// line's "Total amount paid"): 44 pt, radius 12, #F4F4F5, padding 0 12,
/// "RWF" 13/18 600 #71717A then the grouped amount 17 600 tabular at the
/// right; focused: white with a 2 pt blue ring; [hasError]: a 2 pt red ring.
/// [width] 128 by default; null fills the width it is given (wrap it in
/// `Expanded` inside a row). The 44 pt box takes touches 2 pt above and
/// below it ([HitSlop]).
///
/// Canvas 8's plan cards: [textAlign] start puts the amount after the
/// currency, [decimals] as on `MoneyField` (read with `parseTypedAmount` or
/// [onAmountChanged]), and [placeholder] ("amount", #71717A).
class InlinePriceField extends StatelessWidget {
  const InlinePriceField({
    super.key,
    required this.controller,
    required this.semanticLabel,
    this.focusNode,
    this.prefix = 'RWF',
    this.width = 128,
    this.hasError = false,
    this.enabled = true,
    this.maxDigits = 9,
    this.onChanged,
    this.textAlign = TextAlign.right,
    this.decimals = 0,
    this.placeholder,
    this.onAmountChanged,
  });

  final TextEditingController controller;

  /// "Price of Shot", "Total amount paid for Primus 72 cl".
  final String semanticLabel;
  final FocusNode? focusNode;
  final String prefix;
  final double? width;
  final bool hasError;
  final bool enabled;
  final int maxDigits;

  /// Whole units; called only when [decimals] is 0.
  final ValueChanged<int?>? onChanged;
  final TextAlign textAlign;
  final int decimals;
  final String? placeholder;
  final ValueChanged<num?>? onAmountChanged;

  @override
  Widget build(BuildContext context) {
    return _InlineBox(
      focusNode: focusNode,
      hasError: hasError,
      width: width,
      semanticLabel: semanticLabel,
      builder: (context, focus) => Row(
        spacing: 6,
        children: [
          ExcludeSemantics(
            child: Text(
              prefix,
              style: UmoType.sectionHeader.copyWith(
                color: UmoColors.textTertiary,
              ),
            ),
          ),
          Expanded(
            child: _InlineText(
              controller: controller,
              focusNode: focus,
              enabled: enabled,
              keyboardType: amountKeyboard(decimals),
              textAlign: textAlign,
              style: UmoType.amount,
              placeholder: placeholder,
              formatters: [amountFormatter(decimals, maxDigits)],
              onChanged: (text) {
                if (decimals == 0) onChanged?.call(parseDigits(text));
                onAmountChanged?.call(parseTypedAmount(text));
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// The name in a row (.tfield: variant and portion names): the
/// [InlinePriceField] box filling its width (wrap it in `Expanded` inside a
/// row), 17 pt text, placeholder #71717A.
class InlineTextField extends StatelessWidget {
  const InlineTextField({
    super.key,
    required this.controller,
    this.placeholder,
    this.semanticLabel,
    this.focusNode,
    this.hasError = false,
    this.enabled = true,
    this.autofocus = false,
    this.maxLength = 255,
    this.textCapitalization = TextCapitalization.sentences,
    this.textInputAction = TextInputAction.next,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;

  /// "Variant name", "Portion name".
  final String? placeholder;

  /// Defaults to [placeholder].
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool hasError;
  final bool enabled;

  /// A line just added puts the keyboard on its name.
  final bool autofocus;
  final int? maxLength;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return _InlineBox(
      focusNode: focusNode,
      hasError: hasError,
      width: null,
      semanticLabel: semanticLabel ?? placeholder,
      builder: (context, focus) => _InlineText(
        controller: controller,
        focusNode: focus,
        enabled: enabled,
        autofocus: autofocus,
        placeholder: placeholder,
        textCapitalization: textCapitalization,
        textInputAction: textInputAction,
        style: UmoType.body,
        formatters: [
          if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
        ],
        onChanged: onChanged,
        onSubmitted: onSubmitted,
      ),
    );
  }
}

class _InlineBox extends StatefulWidget {
  const _InlineBox({
    required this.focusNode,
    required this.hasError,
    required this.width,
    required this.semanticLabel,
    required this.builder,
  });

  final FocusNode? focusNode;
  final bool hasError;
  final double? width;
  final String? semanticLabel;
  final Widget Function(BuildContext context, FocusNode focus) builder;

  @override
  State<_InlineBox> createState() => _InlineBoxState();
}

class _InlineBoxState extends State<_InlineBox> {
  FocusNode? _ownFocus;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(_InlineBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus)?.removeListener(_rebuild);
      _focus.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_rebuild);
    _ownFocus?.dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focus.hasFocus;
    final ring = widget.hasError
        ? UmoColors.danger
        : focused
        ? UmoColors.primary
        : null;
    final shape = BorderRadius.circular(UmoRadius.control);
    final box = AnimatedContainer(
      duration: UmoMotion.reduced(context) ? Duration.zero : UmoMotion.select,
      curve: UmoMotion.ease,
      width: widget.width,
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: focused ? UmoColors.surface : UmoColors.tile,
        borderRadius: shape,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: shape,
        border: Border.all(color: ring ?? const Color(0x00000000), width: 2),
      ),
      child: widget.builder(context, _focus),
    );
    return MergeSemantics(
      child: Semantics(
        label: widget.semanticLabel,
        child: HitSlop(
          slop: const EdgeInsets.symmetric(vertical: 2),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: _focus.requestFocus,
            child: box,
          ),
        ),
      ),
    );
  }
}

class _InlineText extends StatelessWidget {
  const _InlineText({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.style,
    this.keyboardType,
    this.textAlign = TextAlign.start,
    this.placeholder,
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.formatters = const [],
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final TextStyle style;
  final TextInputType? keyboardType;
  final TextAlign textAlign;
  final String? placeholder;
  final bool autofocus;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter> formatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 2,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        enabled: enabled,
        autofocus: autofocus,
        keyboardType: keyboardType,
        textAlign: textAlign,
        textCapitalization: textCapitalization,
        textInputAction: textInputAction,
        inputFormatters: formatters,
        style: style,
        cursorColor: UmoColors.primary,
        scrollPadding: FormScrollScope.paddingOf(context),
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        decoration: InputDecoration.collapsed(
          hintText: placeholder,
          hintStyle: style.copyWith(color: UmoColors.textTertiary),
        ),
      ),
    );
  }
}
