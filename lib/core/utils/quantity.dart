import 'package:intl/intl.dart';
import 'package:umo_bars_portal/core/utils/money.dart';

final _quantity = NumberFormat('#,##0.###', 'en');

/// True for the piece unit ("pc") and for lines with no unit: counts of
/// these add up as items and units.
bool isPieceUnit(String? unit) {
  final u = unit?.trim().toLowerCase() ?? '';
  return u.isEmpty || u == 'pc' || u == 'pcs';
}

/// A quantity with up to 3 decimals and no trailing zeros, plus its unit
/// unless it is a piece: "6", "0.5 kg", "1,250 g".
///
/// Inventory passes [alwaysUnit] so the unit is always printed, "pc"
/// included and standing in for a missing one, with the U+2212 minus:
/// "86 pc", "0.5 pc", "−2 pc", "12 Bottle". With [signed] (stock count
/// changes) a rise also carries its sign: "+2 pc", "−2 pc", "0 pc".
String formatQuantity(
  num? quantity, {
  String? unit,
  bool alwaysUnit = false,
  bool signed = false,
}) {
  final value = parseAmount(quantity);
  if (alwaysUnit) {
    final u = unit?.trim() ?? '';
    final figure = _quantity.format(value.abs());
    // "-0.0001" rounds to "0": no sign then.
    final sign = figure == '0'
        ? ''
        : value < 0
        ? '−'
        : signed
        ? '+'
        : '';
    return '$sign$figure ${u.isEmpty ? 'pc' : u}';
  }
  final figure = _quantity.format(value);
  return isPieceUnit(unit) ? figure : '$figure ${unit!.trim()}';
}

/// An item line's hint: "3 × RWF 1,500", "0.5 kg × RWF 6,000".
String formatQuantityLine(
  num? quantity,
  num? unitPrice, {
  String? unit,
  String currency = 'RWF',
}) =>
    '${formatQuantity(quantity, unit: unit)} × '
    '${formatMoney(unitPrice, currency: currency)}';
