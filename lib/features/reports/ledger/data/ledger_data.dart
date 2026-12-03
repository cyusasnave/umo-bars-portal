import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/features/reports/shared/data/reports_repository.dart';

// GET /core/report/general-ledger, /core/report/{id}/transactions and
// /core/ledger/{id} (contract-statements.json). Every amount arrives as the
// API's formatted string ("RWF -50,000") and is kept raw for
// `apiDisplayAmount` / `apiMoneyNumber`.

const kLedgerPageSize = 20;

String? _text(Object? value) {
  if (value == null || value is Map || value is List) return null;
  final text = '$value'.trim();
  return text.isEmpty ? null : text;
}

/// What a general ledger row hands to its transactions (the route's
/// `extra`), so the title shows at once.
@immutable
class LedgerSeed {
  const LedgerSeed({required this.name, this.code});

  final String name;
  final String? code;

  /// The route's `extra`: a [LedgerSeed], or a bare name; null otherwise.
  static LedgerSeed? from(Object? extra) => switch (extra) {
    LedgerSeed seed when seed.name.trim().isNotEmpty => seed,
    String name when name.trim().isNotEmpty => LedgerSeed(name: name.trim()),
    _ => null,
  };
}

/// One general ledger row: debits, credits and the balance signed by the
/// ledger's type (the server's), for the period and filters.
@immutable
class LedgerRow {
  const LedgerRow({
    required this.id,
    required this.name,
    this.code,
    this.totalDebits,
    this.totalCredits,
    this.balance,
  });

  factory LedgerRow.fromJson(JsonMap json) => LedgerRow(
    id: _text(json['ledger_id']) ?? '',
    name: _text(json['ledger_name']) ?? '',
    code: _text(json['ledger_code']),
    totalDebits: json['total_debits'],
    totalCredits: json['total_credits'],
    balance: json['balance'],
  );

  final String id;
  final String name;
  final String? code;
  final Object? totalDebits;
  final Object? totalCredits;
  final Object? balance;

  /// The portal's Ledger column: "015 - Bank of Kigali", the name alone
  /// without a code.
  String get exportLabel => code == null ? name : '$code - $name';
}

/// One transaction row: one per voucher item of a ledger entry, so
/// [transactionId] repeats and the amounts are the server's pro-rata split.
@immutable
class LedgerTransaction {
  const LedgerTransaction({
    required this.transactionId,
    this.itemId,
    this.date,
    this.description,
    this.side,
    this.amount,
    this.voucherType,
    this.voucherNo,
    this.itemName,
    this.balance,
  });

  factory LedgerTransaction.fromJson(JsonMap json) {
    final day = _text(json['transaction_date']);
    final parsed = day == null ? null : DateTime.tryParse(day);
    return LedgerTransaction(
      transactionId: _text(json['transaction_id']) ?? '',
      itemId: _text(json['item_id']),
      date: parsed == null ? null : dateOnly(parsed),
      description: _text(json['description']),
      side: _text(json['transaction_type']),
      amount: json['amount'],
      voucherType: _text(json['voucher_type']),
      voucherNo: _text(json['voucher_no']),
      itemName: _text(json['item_name']),
      balance: json['balance'] ?? json['running_balance'],
    );
  }

  final String transactionId;
  final String? itemId;

  /// The business day ('yyyy-MM-dd').
  final DateTime? date;
  final String? description;

  /// DEBIT or CREDIT.
  final String? side;
  final Object? amount;

  /// PAYMENT, RECEIPT, JOURNAL, PURCHASE, SALES, CONTRA, CREDIT_SALES.
  final String? voucherType;
  final String? voucherNo;

  /// 'N/A', or the voucher type echoed, when the entry has no item.
  final String? itemName;

  /// The running balance after this row (debits − credits for every
  /// ledger type, so credit-normal ledgers run negative).
  final Object? balance;

  /// Pages are cut on whole entries and can repeat the last one: rows are
  /// told apart by transaction and item (the first copy is kept).
  String? get key =>
      transactionId.isEmpty ? null : '$transactionId|${itemId ?? ''}';
}

/// GET /core/report/general-ledger: by ledger name; only ledgers with entries
/// in the filters. `metadata.ledgerBalance` is not shown (owner, 2/12).
class GeneralLedgerRequest extends ApiRequest<Paged<LedgerRow>> {
  GeneralLedgerRequest(ListParams params, {super.cancelToken})
    : super(
        path: '/core/report/general-ledger',
        method: HttpMethod.get,
        queryParameters: params.toQuery(),
        decoder: (body) => Paged.fromJson(body, LedgerRow.fromJson),
      );
}

/// GET /core/report/{ledgerId}/transactions: oldest first, with the four
/// string totals in `metadata` (read from [Paged.rawMetadata]).
class LedgerTransactionsRequest extends ApiRequest<Paged<LedgerTransaction>> {
  LedgerTransactionsRequest(
    String ledgerId,
    ListParams params, {
    super.cancelToken,
  }) : super(
         path: '/core/report/${Uri.encodeComponent(ledgerId)}/transactions',
         method: HttpMethod.get,
         queryParameters: params.toQuery(),
         decoder: (body) => Paged.fromJson(body, LedgerTransaction.fromJson),
       );
}

/// GET /core/ledger/{id}: the ledger's name, for a transactions screen
/// opened without one (404 / 403 when it's gone or not this business's).
class LedgerNameRequest extends ApiRequest<String?> {
  LedgerNameRequest(String ledgerId, {super.cancelToken})
    : super(
        path: '/core/ledger/${Uri.encodeComponent(ledgerId)}',
        method: HttpMethod.get,
        decoder: (body) => _text(asJsonMap(envelopeData(body))['ledgerName']),
      );
}

extension LedgerReports on ReportsRepository {
  Future<Paged<LedgerRow>> generalLedger(
    ListParams params, {
    CancelToken? cancelToken,
  }) => get(() => GeneralLedgerRequest(params, cancelToken: cancelToken));

  Future<Paged<LedgerTransaction>> ledgerTransactions(
    String ledgerId,
    ListParams params, {
    CancelToken? cancelToken,
  }) => get(
    () => LedgerTransactionsRequest(ledgerId, params, cancelToken: cancelToken),
  );

  Future<String?> ledgerName(String ledgerId, {CancelToken? cancelToken}) =>
      get(() => LedgerNameRequest(ledgerId, cancelToken: cancelToken));
}
