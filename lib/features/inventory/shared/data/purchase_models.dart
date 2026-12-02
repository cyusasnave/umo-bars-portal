import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/text.dart';

// Core omits null fields (NON_NULL); items and attachments are always lists.
// Money and quantities are BigDecimals: num.

String? _text(Object? value) {
  final text = value == null ? '' : '$value'.trim();
  return text.isEmpty ? null : text;
}

String _id(Object? value) => value == null ? '' : '$value';

num? _num(Object? value) => value == null ? null : parseAmount(value);

bool _bool(Object? value) =>
    value == true || (value is String && value.toLowerCase() == 'true');

List<T> _list<T>(Object? value, T Function(JsonMap json) fromJson) =>
    value is List
    ? value.map((item) => fromJson(asJsonMap(item))).toList(growable: false)
    : const [];

/// `items[]` of a purchase (top-level lines only). Item ids change on every
/// edit.
@immutable
class PurchaseItem {
  const PurchaseItem({
    required this.id,
    required this.name,
    this.code,
    this.productId,
    this.productVariantId,
    this.variantName,
    this.quantity = 0,
    this.returnedQuantity = 0,
    this.unit,
    this.unitPrice = 0,
    this.unitCost = 0,
    this.totalPrice = 0,
    this.description,
  });

  factory PurchaseItem.fromJson(JsonMap json) => PurchaseItem(
    id: _id(json['id']),
    name: _text(json['name']) ?? '',
    code: _text(json['code']),
    productId: _text(json['productId']),
    productVariantId: _text(json['productVariantId']),
    variantName: _text(json['variantName']),
    quantity: parseAmount(json['quantity']),
    returnedQuantity: parseAmount(json['returnedQuantity']),
    unit: _text(json['unit']),
    unitPrice: parseAmount(json['unitPrice']),
    unitCost: parseAmount(json['unitCost']),
    totalPrice: parseAmount(json['totalPrice']),
    description: _text(json['description']),
  );

  final String id;

  /// The product's name; an independent variant's own name; "Portion -
  /// Product" for a portion variant. Shown as the API writes it.
  final String name;
  final String? code;
  final String? productId;

  /// Omitted for plain and portion products.
  final String? productVariantId;
  final String? variantName;
  final num quantity;

  /// Non-rejected supplier returns of this line; 0 when none (and again
  /// after the purchase is edited).
  final num returnedQuantity;

  /// Short name ("pc").
  final String? unit;

  /// The unit cost the purchase was booked at (2 dp); same as [unitCost].
  final num unitPrice;
  final num unitCost;

  /// quantity × unitPrice (2 dp): may not add up to the purchase amount.
  final num totalPrice;
  final String? description;
}

/// `attachments[]`: no file name or size, only the URL.
@immutable
class PurchaseAttachment {
  const PurchaseAttachment({required this.id, required this.url});

  factory PurchaseAttachment.fromJson(JsonMap json) =>
      PurchaseAttachment(id: _id(json['id']), url: _text(json['url']) ?? '');

  final String id;
  final String url;

  /// The URL's last path segment, as the portal names it.
  String get fileName => fileNameFromUrl(url);
}

/// A purchase voucher (GET /core/voucher/purchase, /core/voucher/{id}).
/// Create and update answer without items or attachments: read it again.
@immutable
class Purchase {
  const Purchase({
    required this.id,
    required this.no,
    this.type,
    this.date,
    this.createdOn,
    this.partyName,
    this.account,
    this.ledger,
    this.amount = 0,
    this.currency,
    this.preview,
    this.description,
    this.creator,
    this.items = const [],
    this.attachments = const [],
  });

  factory Purchase.fromJson(JsonMap json) => Purchase(
    id: _id(json['id']),
    no: _text(json['no']) ?? '',
    type: _text(json['type']),
    date: parseIsoDate(json['date']),
    createdOn: parseApiDateTime(json['createdOn']),
    partyName: _text(json['partyName']),
    account: _text(json['account']),
    ledger: _text(json['ledger']),
    amount: parseAmount(json['amount']),
    currency: _text(json['currency']),
    preview: _text(json['preview']),
    description: _text(json['description']),
    creator: _text(json['creator']),
    items: _list(json['items'], PurchaseItem.fromJson),
    attachments: _list(json['attachments'], PurchaseAttachment.fromJson),
  );

  final String id;

  /// "PUV-45", shown as sent.
  final String no;

  /// "PURCHASE"; GET /core/voucher/{id} returns any voucher type.
  final String? type;

  /// The voucher (business) date.
  final DateTime? date;

  /// When it was saved (lists sort on it); not shown.
  final DateTime? createdOn;

  /// The supplier's name saved with the purchase; can be omitted.
  final String? partyName;

  /// "Paid from": the account's ledger name (no id is returned).
  final String? account;
  final String? ledger;

  /// The sum of the lines' paid totals: the purchase total.
  final num amount;
  final String? currency;

  /// The Goods Received Note PDF's absolute URL (new on every edit).
  final String? preview;
  final String? description;

  /// Not shown.
  final String? creator;
  final List<PurchaseItem> items;
  final List<PurchaseAttachment> attachments;

  bool get isPurchase => type == null || type!.toUpperCase() == 'PURCHASE';
}

enum PurchaseDraftStatus {
  pending('PENDING'),
  completed('COMPLETED'),
  unknown('');

  const PurchaseDraftStatus(this.wire);

  final String wire;

  static PurchaseDraftStatus parse(Object? value) {
    final wire = _text(value)?.toUpperCase();
    return PurchaseDraftStatus.values.firstWhere(
      (s) => s != PurchaseDraftStatus.unknown && s.wire == wire,
      orElse: () => PurchaseDraftStatus.unknown,
    );
  }
}

/// `items[]` of a pending purchase.
@immutable
class PurchaseDraftItem {
  const PurchaseDraftItem({
    required this.id,
    required this.productId,
    required this.productName,
    this.productVariantId,
    this.variantName,
    this.productCode,
    this.unit,
    this.quantity = 0,
    this.totalAmount = 0,
    this.unitCost = 0,
    this.currentUnitCost,
    this.updateProductUnitCost = false,
  });

  factory PurchaseDraftItem.fromJson(JsonMap json) => PurchaseDraftItem(
    id: _id(json['id']),
    productId: _id(json['productId']),
    productName: _text(json['productName']) ?? '',
    productVariantId: _text(json['productVariantId']),
    variantName: _text(json['variantName']),
    productCode: _text(json['productCode']),
    unit: _text(json['unit']),
    quantity: parseAmount(json['quantity']),
    totalAmount: parseAmount(json['totalAmount']),
    unitCost: parseAmount(json['unitCost']),
    currentUnitCost: _num(json['currentUnitCost']),
    updateProductUnitCost: _bool(json['updateProductUnitCost']),
  );

  final String id;
  final String productId;
  final String productName;
  final String? productVariantId;
  final String? variantName;
  final String? productCode;
  final String? unit;

  /// Whole.
  final num quantity;

  /// The line total (2 dp).
  final num totalAmount;

  /// totalAmount ÷ quantity (2 dp).
  final num unitCost;

  /// The product's or variant's unit cost now; omitted when unknown.
  final num? currentUnitCost;
  final bool updateProductUnitCost;

  /// variantName, else productName (the portal's rule).
  String get displayName => variantName ?? productName;
}

/// A pending purchase the bar app recorded (stock already added).
@immutable
class PurchaseDraft {
  const PurchaseDraft({
    required this.id,
    required this.referenceNo,
    this.receivedDate,
    this.status = PurchaseDraftStatus.unknown,
    this.totalAmount = 0,
    this.description,
    this.creatorName,
    this.voucherId,
    this.voucherNo,
    this.createdOn,
    this.createdTime,
    this.items = const [],
  });

  factory PurchaseDraft.fromJson(JsonMap json) {
    final createdOn = _text(json['createdOn']);
    return PurchaseDraft(
      id: _id(json['id']),
      referenceNo: _text(json['referenceNo']) ?? '',
      receivedDate: parseIsoDate(json['receivedDate']),
      status: PurchaseDraftStatus.parse(json['status']),
      totalAmount: parseAmount(json['totalAmount']),
      description: _text(json['description']),
      creatorName: _text(json['creatorName']),
      voucherId: _text(json['voucherId']),
      voucherNo: _text(json['voucherNo']),
      createdOn: parseApiDateTime(createdOn),
      createdTime: createdOn != null && createdOn.length >= 16
          ? createdOn.substring(11, 16)
          : null,
      items: _list(json['items'], PurchaseDraftItem.fromJson),
    );
  }

  final String id;

  /// "PD-12", shown as sent.
  final String referenceNo;

  /// The night the delivery was received (the row's day).
  final DateTime? receivedDate;
  final PurchaseDraftStatus status;
  final num totalAmount;
  final String? description;

  /// Who recorded it in the bar app.
  final String? creatorName;

  /// Set once completed.
  final String? voucherId;
  final String? voucherNo;
  final DateTime? createdOn;

  /// "17:40": characters 11–16 of createdOn (the row's time).
  final String? createdTime;
  final List<PurchaseDraftItem> items;

  bool get isCompleted => status == PurchaseDraftStatus.completed;
}
