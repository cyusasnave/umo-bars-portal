import 'package:intl/intl.dart';
import 'package:umo_bars_portal/core/l10n/generated/app_localizations.dart';
import 'package:umo_bars_portal/core/utils/money.dart';

// The statements, trial balance, general ledger and transactions send every
// amount pre-formatted: "{code} {#,##0}", negatives "RWF -50,000" (hyphen
// after the code), a null amount "0" with no code, and cash flow's empty
// category total the number 0 (critic 14 and 46). Screens show those strings
// as sent; these helpers read them for sums, zero checks, spreadsheet cells
// and screen readers.

final _prefix = RegExp(r'^\s*([A-Za-z]{2,4})\s?');
final _grouped = NumberFormat('#,##0', 'en');

/// The number in an API amount: a num as is; a string without its currency
/// prefix, spaces and commas ("RWF -50,000" → -50000, "1,200" → 1200); 0 for
/// anything else.
num apiMoneyNumber(Object? value) {
  if (value is num) return value.isFinite ? value : 0;
  if (value is! String) return 0;
  final digits = value
      .replaceFirst(_prefix, '')
      .replaceAll('−', '-')
      .replaceAll(RegExp(r'[\s,]'), '');
  final parsed = num.tryParse(digits);
  return parsed == null || !parsed.isFinite ? 0 : parsed;
}

/// The currency code in front of an API amount ("RWF"); null for a bare
/// number or anything else.
String? apiCurrencyCode(Object? value) {
  if (value is! String) return null;
  return _prefix.firstMatch(value)?.group(1);
}

/// The first currency code among [values] (siblings of a bare amount).
String? firstApiCurrencyCode(Iterable<Object?> values) {
  for (final value in values) {
    final code = apiCurrencyCode(value);
    if (code != null) return code;
  }
  return null;
}

/// True for "RWF 0", "RWF -0", "0", the number 0 and null.
bool isZeroApiAmount(Object? value) => apiMoneyNumber(value) == 0;

/// True for an amount below zero ("RWF -50,000").
bool isNegativeApiAmount(Object? value) => apiMoneyNumber(value) < 0;

/// [amount] written the way the API writes it: "{code} {#,##0}" with "-"
/// after the code ("RWF -50,000"), or the bare figure without a code. For
/// the one sum the app makes itself, the balance sheet's Liabilities +
/// equity.
String apiMoneyText(num amount, {String? currency}) {
  final rounded = amount.round();
  final figure = '${rounded < 0 ? '-' : ''}${_grouped.format(rounded.abs())}';
  return currency == null ? figure : '$currency $figure';
}

/// What a screen shows for an API amount: a string with its code verbatim
/// (trimmed); a bare number (string or num, cash flow's 0) in full with
/// [currency], the code of a sibling amount ("RWF 0").
String apiDisplayAmount(Object? value, {String? currency}) {
  if (value is String && apiCurrencyCode(value) != null) return value.trim();
  return formatMoney(apiMoneyNumber(value), currency: currency ?? 'RWF');
}

/// An API amount as screen readers should say it: "RWF -50,000" → "minus RWF
/// 50,000" (the sign sits after the code, so [spokenSignedText] misses it).
String spokenApiMoney(
  AppLocalizations l10n,
  Object? value, {
  String? currency,
}) {
  final rounded = apiMoneyNumber(value).round();
  final code = apiCurrencyCode(value) ?? currency ?? 'RWF';
  final positive = '$code ${_grouped.format(rounded.abs())}';
  return rounded < 0 ? l10n.amountMinusA11y(positive) : positive;
}
