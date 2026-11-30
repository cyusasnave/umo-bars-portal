import 'package:intl/intl.dart';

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

enum MoneySign { minus, plus }

/// Credit-mode subtraction and addition lines: `− RWF 96,000`, `+ RWF 22,000`.
String formatSignedMoney(
  num? amount,
  MoneySign sign, {
  String currency = 'RWF',
}) {
  final glyph = sign == MoneySign.minus ? '−' : '+';
  return '$glyph ${formatMoney(parseAmount(amount).abs(), currency: currency)}';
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
