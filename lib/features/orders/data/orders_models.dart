import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';

// Core omits null fields (NON_NULL) and sends BigDecimals as numbers that can
// carry decimals: every field is optional here and every amount is a num.

/// Trimmed text, or null when absent or blank.
String? _text(Object? value) {
  final text = value == null ? '' : '$value'.trim();
  return text.isEmpty ? null : text;
}

String _id(Object? value) => value == null ? '' : '$value';

num? _amountOrNull(Object? value) => value == null ? null : parseAmount(value);

List<T> _list<T>(Object? value, T Function(JsonMap json) fromJson) =>
    value is List
    ? value.map((item) => fromJson(asJsonMap(item))).toList(growable: false)
    : const [];

/// The two draft statuses the bars POS writes (exact, case-sensitive).
enum DraftStatus {
  /// Open tab.
  open('ORDER_PLACED'),

  /// Bill printed, waiting to be closed (Paid tab).
  billed('BILLED');

  const DraftStatus(this.wire);

  final String wire;
}

/// `items[]` of a sale draft.
@immutable
class SaleDraftItem {
  const SaleDraftItem({
    required this.id,
    this.name,
    this.productId,
    this.productVariantId,
    this.quantity = 0,
    this.unit,
    this.unitPrice = 0,
    this.totalPrice = 0,
  });

  factory SaleDraftItem.fromJson(JsonMap json) => SaleDraftItem(
    id: _id(json['id']),
    name: _text(json['name']),
    productId: _text(json['productId']),
    productVariantId: _text(json['productVariantId']),
    quantity: parseAmount(json['quantity']),
    unit: _text(json['unit']),
    unitPrice: parseAmount(json['unitPrice']),
    totalPrice: parseAmount(json['totalPrice']),
  );

  final String id;

  /// The variant's name for a variant, else the product's.
  final String? name;
  final String? productId;
  final String? productVariantId;

  /// Can be fractional (portion and weight products).
  final num quantity;

  /// The unit's short name ("pc", "kg"); null when none.
  final String? unit;
  final num unitPrice;
  final num totalPrice;
}

/// `payments[]` of a split bill (empty unless the bill was split).
@immutable
class SaleDraftPayment {
  const SaleDraftPayment({
    required this.id,
    this.accountId,
    this.accountName,
    this.amount = 0,
    this.payerName,
    this.tipAmount = 0,
  });

  factory SaleDraftPayment.fromJson(JsonMap json) => SaleDraftPayment(
    id: _id(json['id']),
    accountId: _text(json['accountId']),
    accountName: _text(json['accountName']),
    amount: parseAmount(json['amount']),
    payerName: _text(json['payerName']),
    tipAmount: parseAmount(json['tipAmount']),
  );

  final String id;
  final String? accountId;
  final String? accountName;
  final num amount;
  final String? payerName;
  final num tipAmount;

  /// What this part brought in: [amount] + [tipAmount]. The PAID WITH rows
  /// print it, so the parts add up to Handed over (Canvas 3).
  num get withTip => amount + tipAmount;
}

/// One earlier sale a loan payment claim pays towards.
@immutable
class LoanClaimItem {
  const LoanClaimItem({
    this.voucherId,
    this.voucherNo,
    this.tabName,
    this.amount = 0,
  });

  factory LoanClaimItem.fromJson(JsonMap json) => LoanClaimItem(
    voucherId: _text(json['voucherId']),
    voucherNo: _text(json['voucherNo']),
    tabName: _text(json['tabName']),
    amount: parseAmount(json['amount']),
  );

  final String? voucherId;

  /// "CSV-12", as the API sends it.
  final String? voucherNo;
  final String? tabName;
  final num amount;
}

/// `loanClaims[]`: a loan repayment a server took in with this bill,
/// waiting for a manager to confirm it.
@immutable
class LoanClaim {
  const LoanClaim({
    required this.id,
    this.clientId,
    this.clientName,
    this.accountId,
    this.accountName,
    this.amount = 0,
    this.payerName,
    this.declaredOn,
    this.businessDate,
    this.items = const [],
  });

  factory LoanClaim.fromJson(JsonMap json) => LoanClaim(
    id: _id(json['id']),
    clientId: _text(json['clientId']),
    clientName: _text(json['clientName']),
    accountId: _text(json['accountId']),
    accountName: _text(json['accountName']),
    amount: parseAmount(json['amount']),
    payerName: _text(json['payerName']),
    declaredOn: parseApiDateTime(json['declaredOn']),
    businessDate: parseIsoDate(json['businessDate']),
    items: _list(json['items'], LoanClaimItem.fromJson),
  );

  final String id;
  final String? clientId;
  final String? clientName;
  final String? accountId;
  final String? accountName;
  final num amount;
  final String? payerName;

  /// Wall-clock time in the user's zone, never converted.
  final DateTime? declaredOn;
  final DateTime? businessDate;
  final List<LoanClaimItem> items;
}

/// An open tab or a paid bill (GET /core/voucher/sales/draft). A row carries
/// everything the details sheet shows.
@immutable
class SaleDraft {
  const SaleDraft({
    required this.id,
    required this.referenceNo,
    this.referenceName,
    this.nickname,
    this.status,
    this.creatorName,
    this.accountId,
    this.accountName,
    this.clientId,
    this.clientName,
    this.discount = 0,
    this.totalAmount = 0,
    this.description,
    this.isCredit = false,
    this.paidAmount = 0,
    this.tipAmount = 0,
    this.payerName,
    this.settledBy,
    this.isDeclared = false,
    this.settledOn,
    this.createdOn,
    this.businessDate,
    this.items = const [],
    this.payments = const [],
    this.loanClaims = const [],
  });

  factory SaleDraft.fromJson(JsonMap json) => SaleDraft(
    id: _id(json['id']),
    referenceNo: _text(json['referenceNo']) ?? '',
    referenceName: _text(json['referenceName']),
    nickname: _text(json['nickname']),
    status: _text(json['status']),
    creatorName: _text(json['creatorName']),
    accountId: _text(json['accountId']),
    accountName: _text(json['accountName']),
    clientId: _text(json['clientId']),
    clientName: _text(json['clientName']),
    discount: parseAmount(json['discount']),
    totalAmount: parseAmount(json['totalAmount']),
    description: _text(json['description']),
    isCredit: json['isCredit'] == true,
    paidAmount: parseAmount(json['paidAmount']),
    tipAmount: parseAmount(json['tipAmount']),
    payerName: _text(json['payerName']),
    settledBy: _text(json['settledBy']),
    isDeclared: _text(json['settledOn']) != null,
    settledOn: parseApiDateTime(json['settledOn']),
    createdOn: parseApiDateTime(json['createdOn']),
    businessDate: parseIsoDate(json['businessDate']),
    items: _list(json['items'], SaleDraftItem.fromJson),
    payments: _list(json['payments'], SaleDraftPayment.fromJson),
    loanClaims: _list(json['loanClaims'], LoanClaim.fromJson),
  );

  final String id;

  /// The tab number ("SD-1058" or the terminal's own), always sent.
  final String referenceNo;

  /// The tab's name on the terminal (table, area).
  final String? referenceName;
  final String? nickname;

  /// [DraftStatus.wire]: 'ORDER_PLACED' or 'BILLED'.
  final String? status;

  /// The server's full name when the tab was opened.
  final String? creatorName;

  /// Set only when the bill has one payment mode.
  final String? accountId;
  final String? accountName;
  final String? clientId;

  /// The attached client; on a credit bill, who the loan is registered to.
  final String? clientName;

  /// 0 when never set.
  final num discount;

  /// Items total minus [discount], computed by the server: the Open row
  /// amount and the Bill.
  final num totalAmount;

  /// The comment.
  final String? description;
  final bool isCredit;

  /// Money received on a credit bill.
  final num paidAmount;
  final num tipAmount;

  /// Who paid (single payment mode).
  final String? payerName;
  final String? settledBy;

  /// `settledOn` was sent: Declared, else Not declared.
  final bool isDeclared;

  /// Wall-clock times in the user's zone, never converted.
  final DateTime? settledOn;

  /// When the tab was opened.
  final DateTime? createdOn;

  /// The night the tab belongs to; null for legacy tabs (no Earlier day
  /// mark).
  final DateTime? businessDate;
  final List<SaleDraftItem> items;

  /// Empty unless the bill was split.
  final List<SaleDraftPayment> payments;
  final List<LoanClaim> loanClaims;

  bool get isOpen => status == DraftStatus.open.wire;
  bool get isBilled => status == DraftStatus.billed.wire;
}

/// `items[]` of a sale: top-level items only (combo parts are filtered by
/// the server). Cost and margin are never read.
@immutable
class SaleItem {
  const SaleItem({
    required this.id,
    this.name,
    this.code,
    this.productId,
    this.productVariantId,
    this.variantName,
    this.quantity = 0,
    this.returnedQuantity,
    this.unit,
    this.unitPrice = 0,
    this.totalPrice = 0,
    this.description,
    this.isCombo = false,
    this.parentId,
  });

  factory SaleItem.fromJson(JsonMap json) => SaleItem(
    id: _id(json['id']),
    name: _text(json['name']),
    code: _text(json['code']),
    productId: _text(json['productId']),
    productVariantId: _text(json['productVariantId']),
    variantName: _text(json['variantName']),
    quantity: parseAmount(json['quantity']),
    returnedQuantity: _amountOrNull(json['returnedQuantity']),
    unit: _text(json['unit']),
    unitPrice: parseAmount(json['unitPrice']),
    totalPrice: parseAmount(json['totalPrice']),
    description: _text(json['description']),
    isCombo: json['isCombo'] == true,
    parentId: _text(json['parentId']),
  );

  final String id;
  final String? name;
  final String? code;
  final String? productId;
  final String? productVariantId;
  final String? variantName;
  final num quantity;

  /// Set only on cash sales (0 when nothing came back); credit sales never
  /// report it.
  final num? returnedQuantity;
  final String? unit;
  final num unitPrice;
  final num totalPrice;
  final String? description;
  final bool isCombo;
  final String? parentId;
}

/// `payments[]` of a split sale (omitted otherwise).
@immutable
class SalePayment {
  const SalePayment({
    required this.id,
    this.accountId,
    this.account,
    this.amount = 0,
  });

  factory SalePayment.fromJson(JsonMap json) => SalePayment(
    id: _id(json['id']),
    accountId: _text(json['accountId']),
    account: _text(json['account']),
    amount: parseAmount(json['amount']),
  );

  final String id;
  final String? accountId;

  /// The payment mode's ledger name.
  final String? account;
  final num amount;
}

@immutable
class SaleAttachment {
  const SaleAttachment({required this.id, this.url});

  factory SaleAttachment.fromJson(JsonMap json) =>
      SaleAttachment(id: _id(json['id']), url: _text(json['url']));

  final String id;
  final String? url;
}

/// A closed sale (GET /core/voucher/sales rows, GET /core/voucher/{id}).
/// Under a category filter a list row carries only that category's items,
/// amount and discount; the detail is always the whole sale.
@immutable
class Sale {
  const Sale({
    required this.id,
    required this.no,
    this.date,
    this.createdOn,
    this.type,
    this.status,
    this.unpaidAmount,
    this.amount = 0,
    this.discount = 0,
    this.partyName,
    this.account,
    this.currency,
    this.preview,
    this.description,
    this.creator,
    this.tabName,
    this.tipAmount = 0,
    this.tipRecipient,
    this.payerName,
    this.items = const [],
    this.payments = const [],
    this.attachments = const [],
  });

  factory Sale.fromJson(JsonMap json) => Sale(
    id: _id(json['id']),
    no: _text(json['no']) ?? '',
    date: parseIsoDate(json['date']),
    createdOn: parseApiDateTime(json['createdOn']),
    type: _text(json['type']),
    status: _text(json['status']),
    unpaidAmount: _amountOrNull(json['unpaidAmount']),
    amount: parseAmount(json['amount']),
    discount: parseAmount(json['discount']),
    partyName: _text(json['partyName']),
    account: _text(json['account']),
    currency: _text(json['currency']),
    preview: _text(json['preview']),
    description: _text(json['description']),
    creator: _text(json['creator']),
    tabName: _text(json['tabName']),
    tipAmount: parseAmount(json['tipAmount']),
    tipRecipient: _text(json['tipRecipient']),
    payerName: _text(json['payerName']),
    items: _list(json['items'], SaleItem.fromJson),
    payments: _list(json['payments'], SalePayment.fromJson),
    attachments: _list(json['attachments'], SaleAttachment.fromJson),
  );

  static const typeSales = 'SALES';
  static const typeCreditSales = 'CREDIT_SALES';

  final String id;

  /// The sale number with its series prefix ("SV-1047", "CSV-12"), never
  /// stripped.
  final String no;

  /// The business date (voucherDate).
  final DateTime? date;

  /// The real sale time: wall clock in the user's zone, never converted.
  final DateTime? createdOn;

  /// [typeSales] or [typeCreditSales]. A split-paid credit sale comes back
  /// as [typeSales] with no [status].
  final String? type;

  /// 'Unpaid', 'Partially Paid' or 'Paid', only on unsplit credit sales.
  final String? status;

  /// Sent only when above 0; see `unpaidOf` for the rule when it's missing.
  final num? unpaidAmount;

  /// The total after discount.
  final num amount;
  final num discount;

  /// The party typed on the sale; on a credit sale, who the loan is
  /// registered to.
  final String? partyName;

  /// The payment mode's ledger; a credit sale's debtor ledger; a split
  /// sale's ledgers joined with ', '.
  final String? account;
  final String? currency;

  /// The receipt PDF's absolute public URL.
  final String? preview;

  /// The comment (or a legacy 'TAB-…' tab label).
  final String? description;

  /// The server's name.
  final String? creator;
  final String? tabName;
  final num tipAmount;

  /// Who received the tip.
  final String? tipRecipient;
  final String? payerName;
  final List<SaleItem> items;

  /// Only on split sales.
  final List<SalePayment> payments;
  final List<SaleAttachment> attachments;

  bool get isCredit => type == typeCreditSales;
}
