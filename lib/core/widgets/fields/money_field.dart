import 'package:flutter/material.dart';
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
  final ValueChanged<int?>? onChanged;
  final ValueChanged<String>? onSubmitted;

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
              keyboardType: TextInputType.number,
              textInputAction: widget.textInputAction,
              inputFormatters: [
                GroupedDigitsFormatter(maxDigits: widget.maxDigits),
              ],
              style: _amountStyle,
              cursorColor: UmoColors.primary,
              scrollPadding: FormScrollScope.paddingOf(context),
              onChanged: (text) => widget.onChanged?.call(parseDigits(text)),
              onSubmitted: widget.onSubmitted,
              decoration: InputDecoration.collapsed(
                hintText: '0',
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
