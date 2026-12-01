import 'package:intl/intl.dart';
import 'package:umo_bars_portal/core/l10n/generated/app_localizations.dart';

final _grouped = NumberFormat('#,##0', 'en');

/// A finite number from an API value: numbers, numeric strings ("1,200.5"),
/// anything else (null, NaN, garbage) reads 0.
num parseAmount(Object? value) {
  final parsed = switch (value) {
    num v => v,
    String v => num.tryParse(v.replaceAll(',', '').trim()),
    _ => null,
  };
  return parsed == null || !parsed.isFinite ? 0 : parsed;
}

/// Always the full whole amount, never 1.28M: `RWF 1,284,500`, `−RWF 2,200`.
/// Null or NaN reads `RWF 0`.
String formatMoney(num? amount, {String currency = 'RWF'}) {
  final rounded = parseAmount(amount).round();
  final sign = rounded < 0 ? '−' : '';
  return '$sign$currency ${_grouped.format(rounded.abs())}';
}

/// The figure alone, grouped and whole: `9,500`, `−2,200` (money heroes
/// that draw the currency apart).
String formatMoneyFigure(num? amount) {
  final rounded = parseAmount(amount).round();
  return '${rounded < 0 ? '−' : ''}${_grouped.format(rounded.abs())}';
}

enum MoneySign { minus, plus }

/// Credit-mode subtraction and addition lines: `− RWF 96,000`, `+ RWF 22,000`.
/// [compact] drops the space, as Canvas 3 and later draw them: `−RWF 800`,
/// `+RWF 1,000`.
String formatSignedMoney(
  num? amount,
  MoneySign sign, {
  String currency = 'RWF',
  bool compact = false,
}) {
  final glyph = sign == MoneySign.minus ? '−' : '+';
  final money = formatMoney(parseAmount(amount).abs(), currency: currency);
  return compact ? '$glyph$money' : '$glyph $money';
}

/// A signed amount as screen readers should say it ("plus RWF 1,000",
/// "minus RWF 800"): the − glyph isn't read reliably.
String spokenSignedMoney(
  AppLocalizations l10n,
  num? amount,
  MoneySign sign, {
  String currency = 'RWF',
}) {
  final money = formatMoney(parseAmount(amount).abs(), currency: currency);
  return sign == MoneySign.minus
      ? l10n.amountMinusA11y(money)
      : l10n.amountPlusA11y(money);
}

/// [text] with a leading `+`, `−` or `-` spoken as a word ("−RWF 800" →
/// "minus RWF 800"); other text is returned as is.
String spokenSignedText(AppLocalizations l10n, String text) {
  final trimmed = text.trimLeft();
  if (trimmed.isEmpty) return text;
  final rest = trimmed.substring(1).trimLeft();
  return switch (trimmed[0]) {
    '+' => l10n.amountPlusA11y(rest),
    '−' || '-' => l10n.amountMinusA11y(rest),
    _ => text,
  };
}

/// Counts and quantities with thousands separators: `1,240`.
String formatCount(num? value) => _grouped.format(parseAmount(value));

/// [part] as a fraction of [total], 0 when the total is 0 (portal `pct`).
double shareOf(num? part, num? total) {
  final t = parseAmount(total);
  if (t <= 0) return 0;
  return (parseAmount(part) / t).toDouble();
}

/// `46%`, rounded like the portal.
String formatShare(num? part, num? total) =>
    '${(shareOf(part, total) * 100).round()}%';
