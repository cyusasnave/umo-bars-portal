import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';

/// The field that opens a picker sheet (.pick: Voucher date, Supplier, Paid
/// from, Date): min 60, radius 16, white with the solid ring (2 pt red on
/// [hasError]), padding 8 12 8 16, gap 12; the 22 pt #71717A [icon], the
/// 12/16 600 #52525B [label] over the 17/22 500 [value] (or the 400 #71717A
/// [placeholder]), an optional 13/18 #52525B [detail] ("Current balance RWF
/// 420,000") or a money account's [balance], then the chevron. One button
/// for screen readers: "{label}, {value}" (or "none selected"), then the
/// detail or the balance.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
    this.placeholder,
    this.detail,
    this.balance,
    this.hasError = false,
    this.semanticLabel,
  });

  final IconData icon;
  final String label;
  final String? value;

  /// "Select supplier"; shown while [value] is null.
  final String? placeholder;
  final String? detail;

  /// The Canvas 5 balance line (.pb) under the value; the caller works out
  /// the figures (the form owns the balance rules).
  final BalanceDetail? balance;
  final bool hasError;

  /// Null shows the field disabled (while saving).
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    final shown = value ?? placeholder;
    final balance = this.balance;
    final l10n = context.l10n;
    return Pressable(
      onTap: onTap,
      haptic: UmoHaptic.selection,
      scale: 0.98,
      excludeSemantics: true,
      semanticLabel:
          semanticLabel ??
          [
            label,
            value ?? l10n.noneSelected,
            ?detail,
            ?balance?.semanticsOf(l10n),
          ].join(', '),
      child: SolidFieldFrame(
        hasError: hasError,
        minHeight: 60,
        padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 2,
          child: Row(
            spacing: 12,
            children: [
              Icon(icon, size: 22, color: UmoColors.textTertiary),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: 2,
                  children: [
                    Text(label, style: _labelStyle),
                    if (shown != null)
                      Text(
                        shown,
                        style: value != null ? _valueStyle : _placeholderStyle,
                      ),
                    if (detail case final detail?)
                      Text(detail, style: UmoType.footnote),
                    if (balance != null) _BalanceLine(balance),
                  ],
                ),
              ),
              const Icon(
                Symbols.chevron_right_rounded,
                size: 20,
                color: UmoColors.chevron,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A money account's balance in a [PickerField]: [before] alone ("Balance
/// RWF 420,000"), or with [after] once an amount moves it ("RWF 420,000 →
/// RWF 400,000"). Figures in [currency], debit-positive, never flipped.
@immutable
class BalanceDetail {
  const BalanceDetail({
    required this.before,
    this.after,
    this.currency = 'RWF',
  });

  final num before;

  /// Null until an amount is typed, or while it equals the saved one.
  final num? after;
  final String currency;

  /// "balance RWF 420,000, after this minus RWF 20,000": the − glyph is
  /// spoken as "minus".
  String semanticsOf(AppLocalizations l10n) {
    String money(num n) =>
        spokenSignedText(l10n, formatMoney(n, currency: currency));
    final after = this.after;
    return [
      l10n.finPickerBalanceA11y(money(before)),
      if (after != null) l10n.finPickerAfterA11y(money(after)),
    ].join(', ');
  }

  @override
  bool operator ==(Object other) =>
      other is BalanceDetail &&
      other.before == before &&
      other.after == after &&
      other.currency == currency;

  @override
  int get hashCode => Object.hash(before, after, currency);
}

/// `.pb`: 13/18 #52525B tabular, 4 pt gaps, arrow_forward 14; a negative
/// "after" in #B91C1C 600. It wraps under the value at large sizes.
class _BalanceLine extends StatelessWidget {
  const _BalanceLine(this.balance);

  final BalanceDetail balance;

  @override
  Widget build(BuildContext context) {
    final before = formatMoney(balance.before, currency: balance.currency);
    final after = balance.after;
    if (after == null) {
      return Text(context.l10n.finBalance(before), style: UmoType.footnote);
    }
    final negative = after.round() < 0;
    return Wrap(
      spacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(before, style: UmoType.footnote),
        const Icon(
          Symbols.arrow_forward_rounded,
          size: 14,
          color: UmoColors.textSecondary,
        ),
        Text(
          formatMoney(after, currency: balance.currency),
          style: negative ? _negativeStyle : UmoType.footnote,
        ),
      ],
    );
  }
}

final _negativeStyle = UmoType.footnote.copyWith(
  color: UmoColors.danger,
  fontWeight: FontWeight.w600,
);

final _labelStyle = UmoType.caption.copyWith(
  fontWeight: FontWeight.w600,
  color: UmoColors.textSecondary,
);

final _valueStyle = UmoType.bodyStrong.copyWith(
  fontFeatures: const [FontFeature.tabularFigures()],
);

final _placeholderStyle = UmoType.body.copyWith(color: UmoColors.textTertiary);
