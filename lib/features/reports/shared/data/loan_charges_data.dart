import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/features/reports/shared/data/client_loans_data.dart';

String? _text(Object? value) {
  final text = value == null ? '' : '$value'.trim();
  return text.isEmpty ? null : text;
}

String _id(Object? value) => value == null ? '' : '$value';

const _loanCharges = '/core/loan-charge';

/// A loan charged to the employee who made the sale (LoanChargeResponse).
/// Instants ([chargedOn], [revertedOn]) are wall-clock times in the business
/// zone, read with no zone conversion; days are business days.
@immutable
class LoanCharge {
  const LoanCharge({
    required this.id,
    this.groupId,
    required this.voucherId,
    this.voucherNo,
    this.voucherDate,
    this.tabName,
    this.journalVoucherId,
    this.businessDate,
    required this.clientId,
    required this.clientName,
    this.clientPhone,
    this.employeeId,
    this.employeeName,
    this.saleAmount = 0,
    this.paidAmount = 0,
    this.amount = 0,
    this.note,
    this.chargedBy,
    this.chargedOn,
    this.reverted = false,
    this.revertedBy,
    this.revertedOn,
    this.revertReason,
  });

  factory LoanCharge.fromJson(JsonMap json) => LoanCharge(
    id: _id(json['id']),
    groupId: _text(json['groupId']),
    voucherId: _id(json['voucherId']),
    voucherNo: _text(json['voucherNo']),
    voucherDate: parseIsoDate(json['voucherDate']),
    tabName: _text(json['tabName']),
    journalVoucherId: _text(json['journalVoucherId']),
    businessDate: parseIsoDate(json['businessDate']),
    clientId: _id(json['clientId']),
    clientName: _text(json['clientName']) ?? '',
    clientPhone: _text(json['clientPhone']),
    employeeId: _text(json['employeeId']),
    employeeName: _text(json['employeeName']),
    saleAmount: parseAmount(json['saleAmount']),
    paidAmount: parseAmount(json['paidAmount']),
    amount: parseAmount(json['amount']),
    note: _text(json['note']),
    chargedBy: _text(json['chargedBy']),
    chargedOn: parseApiDateTime(json['chargedOn']),
    reverted: json['reverted'] == true,
    revertedBy: _text(json['revertedBy']),
    revertedOn: parseApiDateTime(json['revertedOn']),
    revertReason: _text(json['revertReason']),
  );

  /// The charge (what a revert takes in `ids`).
  final String id;

  /// Shared by the charges of one POST.
  final String? groupId;

  /// The credit sale.
  final String voucherId;
  final String? voucherNo;
  final DateTime? voucherDate;
  final String? tabName;
  final String? journalVoucherId;

  /// The business day the charge was made ("Date charged").
  final DateTime? businessDate;
  final String clientId;
  final String clientName;
  final String? clientPhone;

  /// The sale's maker, who is charged.
  final String? employeeId;

  /// The name stamped on the sale.
  final String? employeeName;
  final num saleAmount;

  /// What had been paid before the charge.
  final num paidAmount;

  /// What was charged: the sale's balance at that moment.
  final num amount;
  final String? note;

  /// A user id: show it as a name through `employeesProvider`, "-" when
  /// unknown.
  final String? chargedBy;
  final DateTime? chargedOn;
  final bool reverted;
  final String? revertedBy;
  final DateTime? revertedOn;
  final String? revertReason;

  /// Rows and summaries: the tab, else the voucher number, else "-". The
  /// details' Sale row shows [voucherNo] (portal).
  String get saleLabel => tabName ?? voucherNo ?? '-';
}

/// A loan the server left uncharged (today only for a pending payment
/// claim), with its reason as sent.
@immutable
class SkippedLoan {
  const SkippedLoan({
    required this.voucherId,
    this.voucherNo,
    required this.clientName,
    this.amount = 0,
    required this.reason,
  });

  factory SkippedLoan.fromJson(JsonMap json) => SkippedLoan(
    voucherId: _id(json['voucherId']),
    voucherNo: _text(json['voucherNo']),
    clientName: _text(json['clientName']) ?? '',
    amount: parseAmount(json['amount']),
    reason: _text(json['reason']) ?? '',
  );

  final String voucherId;
  final String? voucherNo;
  final String clientName;

  /// What it still owes.
  final num amount;
  final String reason;
}

/// What `POST /core/loan-charge` did: a 200 even when every loan was
/// skipped. Show the response's figures, not the form's.
@immutable
class LoanChargeResult {
  const LoanChargeResult({
    this.groupId,
    this.totalCharged = 0,
    this.charges = const [],
    this.skipped = const [],
  });

  factory LoanChargeResult.fromJson(JsonMap json) {
    final charges = json['charges'];
    final skipped = json['skipped'];
    return LoanChargeResult(
      groupId: _text(json['groupId']),
      totalCharged: parseAmount(json['totalCharged']),
      charges: charges is List
          ? charges
                .map((c) => LoanCharge.fromJson(asJsonMap(c)))
                .toList(growable: false)
          : const [],
      skipped: skipped is List
          ? skipped
                .map((s) => SkippedLoan.fromJson(asJsonMap(s)))
                .toList(growable: false)
          : const [],
    );
  }

  final String? groupId;
  final num totalCharged;
  final List<LoanCharge> charges;
  final List<SkippedLoan> skipped;

  /// Every ticked loan was charged: toast and go to Charged loans.
  bool get allCharged => charges.isNotEmpty && skipped.isEmpty;
}

/// GET /core/loan-charge?page=&size=&reverted=[&search=][&startDate=
/// &endDate=][&seller=]: charges in force ([reverted] false) or reverted
/// ones, newest first. [reverted] is always sent (a missing one means in
/// force). The period filters the day the charge was made; [seller] is a
/// contains match on the name stamped on the sale.
/// `metadata.totalCharged` (a number) follows the same filters, the tab
/// included.
class LoanChargesRequest extends ApiRequest<Paged<LoanCharge>> {
  LoanChargesRequest({
    required ListParams params,
    String? seller,
    required bool reverted,
    super.cancelToken,
  }) : super(
         path: _loanCharges,
         method: HttpMethod.get,
         queryParameters: {
           ...safeListParams(params).toQuery(),
           ...sellerFilter(seller),
           'reverted': '$reverted',
         },
         decoder: (body) => Paged.fromJson(body, LoanCharge.fromJson),
       );
}

List<String> _voucherIds(List<String> ids) {
  final unique = {
    for (final id in ids)
      if (id.trim().isNotEmpty) id.trim(),
  }.toList(growable: false);
  // An empty list makes the server charge every open sale in a date range
  // (critic 25): never send one.
  if (unique.isEmpty) {
    throw ArgumentError.value(ids, 'voucherIds', 'must not be empty');
  }
  return unique;
}

String? _optional(String? text) {
  final trimmed = text?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}

/// POST /core/loan-charge {voucherIds, note}: charges the ticked loans to
/// whoever made each sale. All or nothing on an error; a pending payment
/// claim skips a loan. Not idempotent: run it with `ApiRun.run`, never
/// retried. Throws [ArgumentError] for an empty [voucherIds].
class ChargeLoansRequest extends ApiRequest<LoanChargeResult> {
  ChargeLoansRequest({required List<String> voucherIds, String? note})
    : super(
        path: _loanCharges,
        method: HttpMethod.post,
        body: {'voucherIds': _voucherIds(voucherIds), 'note': _optional(note)},
        decoder: (body) => decodeObject(body, LoanChargeResult.fromJson),
      );
}

/// POST /core/loan-charge/revert {ids, reason}: all or none; the loans go
/// back to Client loans. A charge already reverted is a 409. Not
/// idempotent: run it with `ApiRun.run`, never retried.
class RevertLoanChargesRequest extends ApiRequest<String?> {
  RevertLoanChargesRequest({required List<String> ids, String? reason})
    : assert(ids.isNotEmpty),
      super(
        path: '$_loanCharges/revert',
        method: HttpMethod.post,
        body: {'ids': ids, 'reason': _optional(reason)},
        decoder: decodeAck,
      );
}
