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
String formatQuantity(num? quantity, {String? unit}) {
  final figure = _quantity.format(parseAmount(quantity));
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
