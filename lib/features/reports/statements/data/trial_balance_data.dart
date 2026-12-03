import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/features/reports/shared/data/api_money.dart';

/// One trial balance line: the ledger name (user data, merged by name on
/// the server) and its gross debit and credit turnover, as the API wrote
/// them.
@immutable
class TrialBalanceRow {
  const TrialBalanceRow({
    required this.ledger,
    required this.debit,
    required this.credit,
  });

  final String ledger;
  final String debit;
  final String credit;

  bool get debitEmpty => isZeroApiAmount(debit);
  bool get creditEmpty => isZeroApiAmount(credit);
}

/// The trial balance for the business it was fetched for: the ledger rows
/// and the server's own Total row (always its last row, never summed here).
@immutable
class TrialBalanceData {
  const TrialBalanceData({
    required this.businessId,
    required this.rows,
    required this.total,
  });

  final String businessId;
  final List<TrialBalanceRow> rows;
  final TrialBalanceRow? total;

  /// Only the Total row came back (or nothing at all).
  bool get isEmpty => rows.isEmpty;
}

/// GET /core/report/trial-balance[?startDate&endDate][&year][&categoryId]:
/// `{message, data: [{ledger, debit, credit}]}`, the Total row last.
class TrialBalanceRequest extends ApiRequest<TrialBalanceData> {
  TrialBalanceRequest({
    required Map<String, String> query,
    required String businessId,
    required String fallbackCurrency,
    super.cancelToken,
  }) : super(
         path: '/core/report/trial-balance',
         method: HttpMethod.get,
         queryParameters: query,
         decoder: (body) => decodeTrialBalance(
           body,
           businessId: businessId,
           fallbackCurrency: fallbackCurrency,
         ),
       );
}

TrialBalanceData decodeTrialBalance(
  Object? body, {
  required String businessId,
  required String fallbackCurrency,
}) {
  final data = envelopeData(body);
  final items = [
    if (data is List)
      for (final item in data) asJsonMap(item),
  ];
  final code = firstApiCurrencyCode([
    for (final j in items) ...[j['debit'], j['credit']],
  ]);
  TrialBalanceRow row(Map<String, dynamic> json) => TrialBalanceRow(
    ledger: json['ledger'] == null ? '' : '${json['ledger']}'.trim(),
    debit: apiDisplayAmount(json['debit'], currency: code ?? fallbackCurrency),
    credit: apiDisplayAmount(
      json['credit'],
      currency: code ?? fallbackCurrency,
    ),
  );
  if (items.isEmpty) {
    return TrialBalanceData(
      businessId: businessId,
      rows: const [],
      total: null,
    );
  }
  return TrialBalanceData(
    businessId: businessId,
    rows: [for (final j in items.take(items.length - 1)) row(j)],
    total: row(items.last),
  );
}
