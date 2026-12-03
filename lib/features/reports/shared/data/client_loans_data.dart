import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';

String? _text(Object? value) {
  final text = value == null ? '' : '$value'.trim();
  return text.isEmpty ? null : text;
}

String _id(Object? value) => value == null ? '' : '$value';

/// One open loan of a client: an Unpaid or Partially Paid credit sale.
/// [id] is the sale (what `POST /core/loan-charge` takes in `voucherIds`).
@immutable
class ClientLoan {
  const ClientLoan({
    required this.id,
    this.voucherNo,
    this.voucherDate,
    this.createdBy,
    this.serverName,
    this.tabName,
    this.billLabel,
    this.totalAmount = 0,
    this.paidAmount = 0,
    this.outstandingAmount = 0,
  });

  factory ClientLoan.fromJson(JsonMap json) => ClientLoan(
    id: _id(json['id']),
    voucherNo: _text(json['voucher_no']),
    voucherDate: parseIsoDate(json['voucher_date']),
    createdBy: _text(json['created_by']),
    serverName: _text(json['server_name']),
    tabName: _text(json['tab_name']),
    billLabel: _text(json['bill_label']),
    totalAmount: parseAmount(json['total_amount']),
    paidAmount: parseAmount(json['paid_amount']),
    outstandingAmount: parseAmount(json['outstanding_amount']),
  );

  final String id;
  final String? voucherNo;

  /// The sale's business day.
  final DateTime? voucherDate;

  /// The employee who made the sale (the charge form's exact match).
  final String? createdBy;

  /// That employee's current full name, else the name stamped on the sale.
  final String? serverName;
  final String? tabName;
  final String? billLabel;
  final num totalAmount;

  /// Confirmed payments only.
  final num paidAmount;

  /// What it still owes: the row's amount and the charge form's "Loan
  /// balance".
  final num outstandingAmount;

  /// The charge form's sale: the bill label, else the voucher number, else
  /// "-".
  String get saleLabel => billLabel ?? voucherNo ?? '-';
}

/// One client with their open loans (GET /core/report/accounts-receivable):
/// [loans] is never empty, newest first; [outstanding] is their sum.
@immutable
class ClientLoans {
  const ClientLoans({
    required this.clientId,
    required this.clientName,
    this.clientPhone,
    this.outstanding = 0,
    this.loans = const [],
  });

  factory ClientLoans.fromJson(JsonMap json) {
    final loans = json['loans'];
    return ClientLoans(
      clientId: _id(json['client_id']),
      clientName: _text(json['client_name']) ?? '',
      clientPhone: _text(json['client_phone']),
      outstanding: parseAmount(json['outstanding']),
      loans: loans is List
          ? loans
                .map((l) => ClientLoan.fromJson(asJsonMap(l)))
                .toList(growable: false)
          : const [],
    );
  }

  final String clientId;
  final String clientName;
  final String? clientPhone;
  final num outstanding;
  final List<ClientLoan> loans;
}

/// Page and size below 1 are a 500 on core.
ListParams safeListParams(ListParams params) => params.copyWith(
  page: params.page < 1 ? 1 : params.page,
  size: params.size < 1 ? 1 : params.size,
);

/// The `seller` filter: trimmed, left out when blank.
Map<String, Object?> sellerFilter(String? seller) {
  final name = seller?.trim() ?? '';
  return name.isEmpty ? const {} : {'seller': name};
}

/// GET /core/report/accounts-receivable?page=&size=[&search=][&startDate=
/// &endDate=][&seller=]: clients with open loans, the client whose newest
/// loan is newest first. `size` counts clients; search, the period (the
/// sale's date) and [seller] (a contains match on the name stamped on the
/// sale) narrow the loans inside each client, and its total with them.
/// `metadata.totalLoanBalance` (a number) covers every page.
class ClientLoansRequest extends ApiRequest<Paged<ClientLoans>> {
  ClientLoansRequest({
    required ListParams params,
    String? seller,
    super.cancelToken,
  }) : super(
         path: clientLoansPath,
         method: HttpMethod.get,
         queryParameters: {
           ...safeListParams(params).toQuery(),
           ...sellerFilter(seller),
         },
         decoder: (body) => Paged.fromJson(body, ClientLoans.fromJson),
       );

  static const clientLoansPath = '/core/report/accounts-receivable';
}
