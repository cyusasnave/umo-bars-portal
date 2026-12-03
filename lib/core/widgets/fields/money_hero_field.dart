import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/number_input.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';

/// The amount hero (.hfld, Canvas 5 payment received and money transfer):
/// radius 20, padding 14 16 12 16, the solid ring (2 pt blue focused, 2 pt
/// red with a red [label] on error); [label] 15/20 600 #52525B over a
/// baseline row 8 pt apart: [currency] 22/28 600 #52525B and the amount
/// 36/48 700 −0.02 em tabular, placeholder "0" #A1A1AA.
///
/// Whole RWF on the number pad, grouped as typed, at most [maxDigits]
/// digits; read it with [parseDigits] or [onChanged]. A figure too wide for
/// the row shrinks down to 28 pt (scaled with the text size) and only then
/// wraps, so it is never clipped. Put the field's `InlineError` 8 pt under
/// it. Inside a `FullScreenFormScaffold` the iOS pad gets the Done bar.
class MoneyHeroField extends StatefulWidget {
  const MoneyHeroField({
    super.key,
    required this.label,
    required this.controller,
    this.focusNode,
    this.currency = 'RWF',
    this.hasError = false,
    this.enabled = true,
    this.autofocus = false,
    this.maxDigits = 9,
    this.semanticLabel,
    this.textInputAction = TextInputAction.next,
    this.onChanged,
    this.onSubmitted,
  });

  /// "Amount".
  final String label;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String currency;
  final bool hasError;
  final bool enabled;

  /// A new voucher opens with the number pad up.
  final bool autofocus;
  final int maxDigits;

  /// Defaults to "{label} in RWF".
  final String? semanticLabel;
  final TextInputAction textInputAction;
  final ValueChanged<int?>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<MoneyHeroField> createState() => _MoneyHeroFieldState();
}

class _MoneyHeroFieldState extends State<MoneyHeroField> {
  static const _full = 36.0;
  static const _smallest = 28.0;
  static const _gap = 8.0;
  // The caret and a hair of room so the last digit never touches the ring.
  static const _caretRoom = 4.0;

  FocusNode? _ownFocus;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(MoneyHeroField oldWidget) {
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

  double _width(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  /// 36 pt while the figure fits the row, else the size that fits, never
  /// under 28 pt.
  TextStyle _amountStyle(BuildContext context, double rowWidth) {
    final base = UmoType.heroInput;
    final text = widget.controller.text.isEmpty ? '0' : widget.controller.text;
    final room =
        rowWidth -
        _width(context, widget.currency, UmoType.heroInputCurrency) -
        _gap -
        _caretRoom;
    final needed = _width(context, text, base);
    if (room <= 0 || needed <= room) return base;
    final size = (_full * room / needed).clamp(_smallest, _full);
    return base.copyWith(fontSize: size, letterSpacing: -0.02 * size);
  }

  @override
  Widget build(BuildContext context) {
    final error = widget.hasError;
    final label = Text(
      widget.label,
      style: UmoType.noticeLead.copyWith(
        color: error ? UmoColors.danger : UmoColors.textSecondary,
      ),
    );

    final amount = LayoutBuilder(
      builder: (context, constraints) => ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final style = _amountStyle(context, constraints.maxWidth);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: _gap,
            children: [
              ExcludeSemantics(
                child: Text(widget.currency, style: UmoType.heroInputCurrency),
              ),
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  enabled: widget.enabled,
                  autofocus: widget.autofocus,
                  keyboardType: TextInputType.number,
                  textInputAction: widget.textInputAction,
                  // One line until the figure is down to 28 pt, then it wraps.
                  minLines: 1,
                  maxLines: null,
                  inputFormatters: [
                    GroupedDigitsFormatter(maxDigits: widget.maxDigits),
                  ],
                  style: style,
                  cursorColor: UmoColors.primary,
                  scrollPadding: FormScrollScope.paddingOf(context),
                  onChanged: (text) =>
                      widget.onChanged?.call(parseDigits(text)),
                  onSubmitted: widget.onSubmitted,
                  decoration: InputDecoration.collapsed(
                    hintText: '0',
                    hintStyle: style.copyWith(color: UmoColors.chevron),
                  ),
                ),
              ),
            ],
          );
        },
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
            minHeight: 0,
            radius: UmoRadius.card,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 2,
              child: Column(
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
