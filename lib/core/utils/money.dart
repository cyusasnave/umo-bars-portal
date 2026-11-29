import 'package:intl/intl.dart';

final _grouped = NumberFormat('#,##0', 'en');

/// Always the full amount, never 1.28M: `RWF 1,284,500`, `−RWF 2,200`.
String formatMoney(num amount, {String currency = 'RWF'}) {
  final sign = amount < 0 ? '−' : '';
  return '$sign$currency ${_grouped.format(amount.abs().round())}';
}

/// Counts and quantities with thousands separators: `1,240`.
String formatCount(num value) => _grouped.format(value);
