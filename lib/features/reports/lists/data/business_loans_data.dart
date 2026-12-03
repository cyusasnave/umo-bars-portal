import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/features/reports/shared/data/client_loans_data.dart';

String? _text(Object? value) {
  final text = value == null ? '' : '$value'.trim();
  return text.isEmpty ? null : text;
}

/// One row of Business loans (GET /core/report/accounts-payable): what is
/// still owed on a creditor ledger for one supplier. The portal shows only
/// the ledger (owner, 2/12), so most rows read "Accounts Payable".
/// [balance] is the server's ABS(credits − debits): never recomputed.
@immutable
class BusinessLoan {
  const BusinessLoan({
    required this.ledgerId,
    required this.ledgerName,
    this.supplierId,
    this.currencyCode,
    this.totalCredits = 0,
    this.totalDebits = 0,
    this.balance = 0,
  });

  factory BusinessLoan.fromJson(JsonMap json) => BusinessLoan(
    ledgerId: _text(json['ledger_id']) ?? '',
    ledgerName: _text(json['ledger_name']) ?? '',
    supplierId: _text(json['supplier_id']),
    currencyCode: _text(json['currency_code']),
    totalCredits: parseAmount(json['total_credits']),
    totalDebits: parseAmount(json['total_debits']),
    balance: parseAmount(json['balance']),
  );

  final String ledgerId;
  final String ledgerName;
  final String? supplierId;
  final String? currencyCode;

  /// "Total loan": bought on credit in the window.
  final num totalCredits;

  /// "Paid loan": paid back in the window.
  final num totalDebits;

  /// "Remaining loan".
  final num balance;

  /// The rows have no id of their own: one per ledger and supplier.
  String get id => '$ledgerId|${supplierId ?? ''}';
}

/// GET /core/report/accounts-payable?page=&size=[&search=][&startDate=
/// &endDate=][&year=]: ledger × supplier rows by remaining loan, largest
/// first; `metadata.totalLoanBalance` covers every page. The year is AND-ed
/// with the dates.
class BusinessLoansRequest extends ApiRequest<Paged<BusinessLoan>> {
  BusinessLoansRequest({
    required ListParams params,
    int? year,
    super.cancelToken,
  }) : super(
         path: businessLoansPath,
         method: HttpMethod.get,
         queryParameters: {
           ...safeListParams(params).toQuery(),
           ...yearFilter(year),
         },
         decoder: (body) => Paged.fromJson(body, BusinessLoan.fromJson),
       );

  static const businessLoansPath = '/core/report/accounts-payable';
}

/// The `year` filter, left out for any year.
Map<String, Object?> yearFilter(int? year) =>
    year == null ? const {} : {'year': '$year'};
