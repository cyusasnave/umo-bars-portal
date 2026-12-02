import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/period.dart';

// Core omits null fields (NON_NULL); items are always lists. Money and
// quantities are BigDecimals: num.

String? _text(Object? value) {
  final text = value == null ? '' : '$value'.trim();
  return text.isEmpty ? null : text;
}

String _id(Object? value) => value == null ? '' : '$value';

num? _num(Object? value) => value == null ? null : parseAmount(value);

List<T> _list<T>(Object? value, T Function(JsonMap json) fromJson) =>
    value is List
    ? value.map((item) => fromJson(asJsonMap(item))).toList(growable: false)
    : const [];

/// One line of a supplier return (`items[]` of StockReturnResponse).
@immutable
class StockReturnItem {
  const StockReturnItem({
    required this.id,
    required this.name,
    this.quantity = 0,
    this.unit,
    this.unitPrice = 0,
    this.totalPrice,
  });

  factory StockReturnItem.fromJson(JsonMap json) => StockReturnItem(
    id: _id(json['id']),
    name: _text(json['name']) ?? '',
    quantity: parseAmount(json['quantity']),
    unit: _text(json['unit']),
    unitPrice: parseAmount(json['unitPrice']),
    totalPrice: _num(json['totalPrice']),
  );

  final String id;
  final String name;
  final num quantity;

  /// Short name ("pc"); shown as "pc" when missing.
  final String? unit;

  /// The purchase line's unit cost.
  final num unitPrice;
  final num? totalPrice;

  num get lineTotal => totalPrice ?? quantity * unitPrice;
}

/// A supplier return (GET /core/stock-return/purchase-return rows). The row
/// holds everything the details sheet shows.
@immutable
class StockReturn {
  const StockReturn({
    required this.id,
    this.date,
    this.referenceVoucherNo,
    this.totalAmount,
    this.notes,
    this.requestedByFullName,
    this.items = const [],
  });

  factory StockReturn.fromJson(JsonMap json) => StockReturn(
    id: _id(json['id']),
    date: parseIsoDate(json['date']),
    referenceVoucherNo: _text(json['referenceVoucherNo']),
    totalAmount: _num(json['totalAmount']),
    notes: _text(json['notes']),
    requestedByFullName: _text(json['requestedByFullName']),
    items: _list(json['items'], StockReturnItem.fromJson),
  );

  final String id;

  /// The business date it was recorded on.
  final DateTime? date;

  /// The purchase number ("PUV-43").
  final String? referenceVoucherNo;
  final num? totalAmount;
  final String? notes;

  /// Who made it; the row and the details leave the name out when missing.
  final String? requestedByFullName;
  final List<StockReturnItem> items;

  num get total =>
      totalAmount ?? items.fold<num>(0, (sum, item) => sum + item.lineTotal);
}

/// A purchase line found by number, with what was already returned.
@immutable
class ReturnableItem {
  const ReturnableItem({
    required this.id,
    required this.name,
    this.productId,
    this.productVariantId,
    this.productType,
    this.quantity = 0,
    this.returnedQuantity = 0,
    this.unit,
    this.unitPrice = 0,
  });

  factory ReturnableItem.fromJson(JsonMap json) => ReturnableItem(
    id: _id(json['id']),
    name: _text(json['name']) ?? '',
    productId: _text(json['productId']),
    productVariantId: _text(json['productVariantId']),
    productType: _text(json['productType']),
    quantity: parseAmount(json['quantity']),
    returnedQuantity: parseAmount(json['returnedQuantity']),
    unit: _text(json['unit']),
    unitPrice: parseAmount(json['unitPrice']),
  );

  /// The voucher item id the return refers to.
  final String id;
  final String name;
  final String? productId;
  final String? productVariantId;

  /// STANDARD, SERVICE or COMBO.
  final String? productType;

  /// Purchased.
  final num quantity;
  final num returnedQuantity;
  final String? unit;

  /// The purchase line's unit cost.
  final num unitPrice;

  num get available => quantity - returnedQuantity;

  /// Whole units that can still go back (the stepper's maximum).
  int get availableUnits => available <= 0 ? 0 : available.floor();

  bool get isService => productType?.toUpperCase() == 'SERVICE';

  bool get returnable => !isService && availableUnits > 0 && productId != null;
}

/// GET /core/stock-return/voucher-no/{no}: any voucher type comes back.
@immutable
class ReturnLookup {
  const ReturnLookup({
    required this.id,
    required this.no,
    this.type,
    this.date,
    this.partyName,
    this.amount,
    this.unpaidAmount,
    this.returnWindowExpired = false,
    this.items = const [],
  });

  factory ReturnLookup.fromJson(JsonMap json) => ReturnLookup(
    id: _id(json['id']),
    no: _text(json['no']) ?? '',
    type: _text(json['type']),
    date: parseIsoDate(json['date']),
    partyName: _text(json['partyName']),
    amount: _num(json['amount']),
    unpaidAmount: _num(json['unpaidAmount']),
    returnWindowExpired: json['returnWindowExpired'] == true,
    items: _list(json['items'], ReturnableItem.fromJson),
  );

  final String id;
  final String no;
  final String? type;
  final DateTime? date;

  /// The supplier.
  final String? partyName;
  final num? amount;

  /// What the purchase still owes; normally omitted (then 0).
  final num? unpaidAmount;
  final bool returnWindowExpired;
  final List<ReturnableItem> items;

  bool get isPurchase => type?.toUpperCase() == 'PURCHASE';

  bool get everythingReturned =>
      items.isNotEmpty && items.every((item) => item.available <= 0);

  /// The portal's needsPaymentMethod for a purchase: the refund is more
  /// than what the purchase still owes.
  bool needsPaymentFor(num value) => value > (unpaidAmount ?? 0);
}

/// What the Supplier returns list shows: its period and the notes search.
@immutable
class ReturnsQuery {
  const ReturnsQuery({this.period, this.search = ''});

  /// Null until T is known.
  final Period? period;

  /// Trimmed; empty sends none.
  final String search;

  @override
  bool operator ==(Object other) =>
      other is ReturnsQuery && other.period == period && other.search == search;

  @override
  int get hashCode => Object.hash(period, search);
}

/// One line of POST /core/stock-return/purchase-return. `unitPrice` is left
/// out: the server then uses the purchase line's own (critic 24).
typedef NewReturnLine = ({
  String voucherItemId,
  String productId,
  String? productVariantId,
  int quantity,
});

@immutable
class NewReturnInput {
  const NewReturnInput({
    required this.voucherId,
    required this.lines,
    this.paymentMethodId,
    this.notes,
  });

  final String voucherId;
  final List<NewReturnLine> lines;
  final String? paymentMethodId;
  final String? notes;

  Map<String, dynamic> toJson() {
    final notes = this.notes?.trim();
    return {
      'voucherId': voucherId,
      'paymentMethodId': ?paymentMethodId,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
      'items': [
        for (final line in lines)
          {
            'voucherItemId': line.voucherItemId,
            'productId': line.productId,
            'productVariantId': ?line.productVariantId,
            'quantity': line.quantity,
          },
      ],
    };
  }
}
