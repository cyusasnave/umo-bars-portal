import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

final _grouped = NumberFormat('#,##0', 'en');

/// The whole number typed in a digits field, ignoring separators and spaces
/// ("10,000" → 10000); null when there is no digit.
int? parseDigits(String text) {
  final digits = text.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return null;
  return int.tryParse(digits);
}

/// [value] grouped the way the money and count fields show it: `10,000`.
String groupDigits(int value) => _grouped.format(value);

/// Digits only, grouped live with commas as they are typed ("10000" →
/// "10,000"), with the caret kept after the same digit. Leading zeros are
/// dropped ("05" → "5"); an edit past [maxDigits] digits is refused. Pastes
/// keep only their digits.
class GroupedDigitsFormatter extends TextInputFormatter {
  const GroupedDigitsFormatter({this.maxDigits = 9});

  final int? maxDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text;
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    final caret = newValue.selection.isValid
        ? newValue.selection.extentOffset.clamp(0, raw.length)
        : raw.length;
    var digitsBeforeCaret = raw
        .substring(0, caret)
        .replaceAll(RegExp(r'\D'), '')
        .length;

    final trimmed = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    digitsBeforeCaret = (digitsBeforeCaret - (digits.length - trimmed.length))
        .clamp(0, trimmed.length);
    digits = trimmed;

    final max = maxDigits;
    if (max != null && digits.length > max) return oldValue;
    if (digits.isEmpty) {
      return const TextEditingValue(
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final text = groupDigits(int.parse(digits));
    var offset = 0;
    var seen = 0;
    while (offset < text.length && seen < digitsBeforeCaret) {
      if (_isDigit(text.codeUnitAt(offset))) seen++;
      offset++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}

/// Digits only, no grouping (weights in g, sizes in ml, typed quantities),
/// at most [maxDigits] of them.
List<TextInputFormatter> digitsOnlyFormatters({int maxDigits = 9}) => [
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(maxDigits),
];

bool _isDigit(int unit) => unit >= 0x30 && unit <= 0x39;
