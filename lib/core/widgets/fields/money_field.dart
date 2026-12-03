import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/number_input.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';

/// The money field (.mfld): label first (13/18 600 #52525B, red on error),
/// then "RWF" 17/24 600 #52525B and the amount 20/28 600 tabular, 6 pt
/// apart, placeholder "0" #A1A1AA; min 64, padding 8 16, the solid ring.
/// Whole RWF on the number pad, grouped as typed ("10,000"), at most
/// [maxDigits] digits. Read the amount with [parseDigits] or [onChanged].
/// Inside a `FullScreenFormScaffold` the iOS pad gets the Done bar by
/// itself; elsewhere put the field in a `KeyboardBarHost`.
///
/// Canvas 8's plan prices: [decimals] (2 for a non-RWF plan) takes up to
/// that many digits after a point on the decimal pad ("1,250.50"); read it
/// with [parseTypedAmount] or [onAmountChanged]. [placeholder] replaces "0"
/// ("amount").
class MoneyField extends StatefulWidget {
  const MoneyField({
    super.key,
    required this.label,
    required this.controller,
    this.focusNode,
    this.currency = 'RWF',
    this.hasError = false,
    this.enabled = true,
    this.maxDigits = 9,
    this.semanticLabel,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.decimals = 0,
    this.placeholder = '0',
    this.onAmountChanged,
  });

  /// "Unit price", "Price", "Promotion price", "Cost for purchase quantity".
  final String label;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String currency;
  final bool hasError;
  final bool enabled;
  final int maxDigits;

  /// Defaults to "{label} in RWF".
  final String? semanticLabel;
  final TextInputAction? textInputAction;

  /// Whole units; called only when [decimals] is 0.
  final ValueChanged<int?>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final int decimals;
  final String placeholder;
  final ValueChanged<num?>? onAmountChanged;

  @override
  State<MoneyField> createState() => _MoneyFieldState();
}

class _MoneyFieldState extends State<MoneyField> {
  FocusNode? _ownFocus;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(MoneyField oldWidget) {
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
    final error = widget.hasError;
    final label = Text(
      widget.label,
      style: UmoType.sectionHeader.copyWith(
        color: error ? UmoColors.danger : UmoColors.textSecondary,
      ),
    );
    final amount = MediaQuery.withClampedTextScaling(
      maxScaleFactor: 2,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: 6,
        children: [
          ExcludeSemantics(child: Text(widget.currency, style: _currencyStyle)),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              enabled: widget.enabled,
              keyboardType: amountKeyboard(widget.decimals),
              textInputAction: widget.textInputAction,
              inputFormatters: [
                amountFormatter(widget.decimals, widget.maxDigits),
              ],
              style: _amountStyle,
              cursorColor: UmoColors.primary,
              scrollPadding: FormScrollScope.paddingOf(context),
              onChanged: (text) {
                if (widget.decimals == 0) {
                  widget.onChanged?.call(parseDigits(text));
                }
                widget.onAmountChanged?.call(parseTypedAmount(text));
              },
              onSubmitted: widget.onSubmitted,
              decoration: InputDecoration.collapsed(
                hintText: widget.placeholder,
                hintStyle: _amountStyle.copyWith(color: UmoColors.chevron),
              ),
            ),
          ),
        ],
      ),
    );

    return MergeSemantics(
      child: Semantics(
        label: widget.semanticLabel ?? context.l10n.pfInRwfA11y(widget.label),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: widget.enabled ? _focus.requestFocus : null,
          child: SolidFieldFrame(
            focused: _focus.hasFocus,
            hasError: error,
            minHeight: 64,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            // The large-text board stops the field's text at 2×.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 2,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                spacing: 2,
                children: [
                  ExcludeSemantics(child: label),
                  amount,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final _currencyStyle = UmoType.bodySemibold.copyWith(
  height: 24 / 17,
  color: UmoColors.textSecondary,
);

final _amountStyle = UmoType.figureValue.copyWith(
  fontSize: 20,
  height: 28 / 20,
  fontWeight: FontWeight.w600,
  color: UmoColors.text,
);

/// The number pad, with a decimal point when [decimals] > 0.
TextInputType amountKeyboard(int decimals) => decimals > 0
    ? const TextInputType.numberWithOptions(decimal: true)
    : TextInputType.number;

/// [GroupedDigitsFormatter] for whole amounts, [GroupedAmountFormatter]
/// with [decimals].
TextInputFormatter amountFormatter(int decimals, int maxDigits) => decimals > 0
    ? GroupedAmountFormatter(decimals: decimals, maxDigits: maxDigits)
    : GroupedDigitsFormatter(maxDigits: maxDigits);

/// The amount typed in a money field ("1,250.5" → 1250.5); null when there
/// is no digit.
num? parseTypedAmount(String text) {
  final clean = text.replaceAll(RegExp(r'[^0-9.]'), '');
  if (!clean.contains(RegExp(r'\d'))) return null;
  return num.tryParse(clean.endsWith('.') ? '${clean}0' : clean);
}

/// [GroupedDigitsFormatter] with up to [decimals] digits after one point:
/// the whole part grouped as typed ("1250.5" → "1,250.5"), a leading point
/// gets its 0 (".5" → "0.5"), and an edit past [maxDigits] whole digits or
/// [decimals] decimals is refused. A comma typed where the point goes (the
/// French pad) becomes the point.
class GroupedAmountFormatter extends TextInputFormatter {
  const GroupedAmountFormatter({this.decimals = 2, this.maxDigits = 9});

  final int decimals;
  final int maxDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var raw = newValue.text;
    final caret = newValue.selection.isValid
        ? newValue.selection.extentOffset.clamp(0, raw.length)
        : raw.length;
    if (raw.length == oldValue.text.length + 1 &&
        caret > 0 &&
        raw[caret - 1] == ',' &&
        raw.replaceRange(caret - 1, caret, '') == oldValue.text &&
        !oldValue.text.contains('.')) {
      raw = raw.replaceRange(caret - 1, caret, '.');
    }

    final kept = StringBuffer();
    var before = 0;
    var point = false;
    for (var i = 0; i < raw.length; i++) {
      final c = raw[i];
      final digit = _isDigitChar(c);
      final keep = digit || (c == '.' && !point);
      if (!keep) continue;
      if (c == '.') point = true;
      kept.write(c);
      if (i < caret) before++;
    }
    final text = kept.toString();
    if (text.isEmpty) {
      return const TextEditingValue(
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final dot = text.indexOf('.');
    final whole = dot < 0 ? text : text.substring(0, dot);
    final fraction = dot < 0 ? null : text.substring(dot + 1);
    if (fraction != null && fraction.length > decimals) return oldValue;

    final trimmed = whole.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    before -= math.min(whole.length - trimmed.length, before);
    if (trimmed.length > maxDigits) return oldValue;
    var wholeText = trimmed.isEmpty ? '' : groupDigits(int.parse(trimmed));
    if (wholeText.isEmpty && fraction != null) {
      wholeText = '0';
      before++;
    }
    final out = fraction == null ? wholeText : '$wholeText.$fraction';

    var offset = 0;
    var seen = 0;
    while (offset < out.length && seen < before) {
      if (out[offset] != ',') seen++;
      offset++;
    }
    return TextEditingValue(
      text: out,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}

bool _isDigitChar(String c) {
  final unit = c.codeUnitAt(0);
  return unit >= 0x30 && unit <= 0x39;
}
