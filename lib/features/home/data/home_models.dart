import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';

/// Amounts under half a cent are treated as nothing (the server skips ledger
/// lines below 0.005 the same way).
const _epsilon = 0.005;

bool _isZero(num value) => value.abs() < _epsilon;
bool _isPositive(num value) => value >= _epsilon;

/// Absent or null (credit-category-only fields are omitted, not sent as null).
num? _optionalAmount(Object? value) =>
    value == null ? null : parseAmount(value);

String _text(Object? value) => value == null ? '' : '$value';

List<T> _list<T>(Object? value, T Function(JsonMap json) fromJson) =>
    value is List
    ? value.map((item) => fromJson(asJsonMap(item))).toList(growable: false)
    : const [];

/// `{name, amount}`: a category's part of a server's or a payment mode's
/// money, or one other-income line.
@immutable
class ReportShare {
  const ReportShare({required this.name, required this.amount});

  factory ReportShare.fromJson(JsonMap json) => ReportShare(
    name: _text(json['name']),
    amount: parseAmount(json['amount']),
  );

  final String name;
  final num amount;
}

/// `totals`: always all seven, zeros when empty. [total] is optional only
/// for servers older than 21/11 (Total sales then falls back to [sales]).
@immutable
class ReportTotals {
  const ReportTotals({
    this.sales = 0,
    this.total,
    this.paid = 0,
    this.credit = 0,
    this.loanPayments = 0,
    this.otherIncome = 0,
    this.paidWithLoans = 0,
  });

  factory ReportTotals.fromJson(JsonMap json) => ReportTotals(
    sales: parseAmount(json['sales']),
    total: _optionalAmount(json['total']),
    paid: parseAmount(json['paid']),
    credit: parseAmount(json['credit']),
    loanPayments: parseAmount(json['loan_payments']),
    otherIncome: parseAmount(json['other_income']),
    paidWithLoans: parseAmount(json['paid_with_loans']),
  );

  /// Bill values: paid + credit.
  final num sales;

  /// sales + other income (the portal's Total card).
  final num? total;

  /// Money received on the period's own bills.
  final num paid;

  /// Still owed on the period's credit bills.
  final num credit;

  /// Recouvrement: payments on credit bills from earlier nights.
  final num loanPayments;
  final num otherIncome;

  /// paid + loan payments + other income: the Paid figure.
  final num paidWithLoans;

  bool get isZero =>
      _isZero(sales) &&
      _isZero(total ?? 0) &&
      _isZero(paid) &&
      _isZero(credit) &&
      _isZero(loanPayments) &&
      _isZero(otherIncome) &&
      _isZero(paidWithLoans);
}

/// `categories[]`, in the business's category order with "Other" last.
@immutable
class ReportCategory {
  const ReportCategory({
    required this.name,
    this.sales = 0,
    this.paid = 0,
    this.loanPayments,
    this.paidWithLoans,
  });

  factory ReportCategory.fromJson(JsonMap json) => ReportCategory(
    name: _text(json['name']),
    sales: parseAmount(json['sales']),
    paid: parseAmount(json['paid']),
    loanPayments: _optionalAmount(json['loan_payments']),
    paidWithLoans: _optionalAmount(json['paid_with_loans']),
  );

  final String name;
  final num sales;

  /// Can be negative on the credit category in credit-category mode.
  final num paid;

  /// Credit-category mode only.
  final num? loanPayments;
  final num? paidWithLoans;
}

/// `servers[]`, busiest first. The nullable fields come only in
/// credit-category mode.
@immutable
class ServerStats {
  const ServerStats({
    required this.name,
    this.paid = 0,
    this.loans = 0,
    this.categories = const [],
    this.sales,
    this.salesCategories = const [],
    this.credit,
    this.toHandIn,
    this.toHandInCategories = const [],
  });

  factory ServerStats.fromJson(JsonMap json) => ServerStats(
    name: _text(json['name']),
    paid: parseAmount(json['paid']),
    loans: parseAmount(json['loans']),
    categories: _list(json['categories'], ReportShare.fromJson),
    sales: _optionalAmount(json['sales']),
    salesCategories: _list(json['sales_categories'], ReportShare.fromJson),
    credit: _optionalAmount(json['credit']),
    toHandIn: _optionalAmount(json['to_hand_in']),
    toHandInCategories: _list(
      json['to_hand_in_categories'],
      ReportShare.fromJson,
    ),
  );

  final String name;

  /// Money received on this server's bills.
  final num paid;

  /// Credit payments (recouvrement) this server took in.
  final num loans;
  final List<ReportShare> categories;
  final num? sales;
  final List<ReportShare> salesCategories;
  final num? credit;

  /// paid + loans: what the server hands in. Can be negative.
  final num? toHandIn;
  final List<ReportShare> toHandInCategories;
}

/// `ledgers[]`: one payment mode, largest first. [categories] is always
/// empty in credit-category mode.
@immutable
class LedgerStats {
  const LedgerStats({
    required this.name,
    required this.amount,
    this.categories = const [],
  });

  factory LedgerStats.fromJson(JsonMap json) => LedgerStats(
    name: _text(json['name']),
    amount: parseAmount(json['amount']),
    categories: _list(json['categories'], ReportShare.fromJson),
  );

  final String name;
  final num amount;
  final List<ReportShare> categories;
}

/// One credit given to a holder. [note] is the bill's description, absent
/// when blank or a legacy "TAB-…" label.
@immutable
class CreditEntry {
  const CreditEntry({required this.server, required this.amount, this.note});

  factory CreditEntry.fromJson(JsonMap json) {
    final note = json['note'];
    return CreditEntry(
      server: _text(json['server']),
      amount: parseAmount(json['amount']),
      note: note is String && note.trim().isNotEmpty ? note.trim() : null,
    );
  }

  final String server;
  final num amount;
  final String? note;
}

/// `credit_holders[]`, largest debt first; credits in the order given.
@immutable
class CreditHolder {
  const CreditHolder({
    required this.name,
    required this.isServer,
    required this.amount,
    this.credits = const [],
  });

  factory CreditHolder.fromJson(JsonMap json) => CreditHolder(
    name: _text(json['name']),
    isServer: json['is_server'] == true,
    amount: parseAmount(json['amount']),
    credits: _list(json['credits'], CreditEntry.fromJson),
  );

  final String name;

  /// The holder's phone matches a staff member's: tagged "Server", else
  /// "Client".
  final bool isServer;
  final num amount;
  final List<CreditEntry> credits;
}

enum BreakdownLineKind {
  /// A product category ("Drinks"), or a ledger's category share.
  category,

  /// Loan payments: Paid's "Credit payments" line, and a ledger's
  /// "Recouvrement" share. [BreakdownLine.name] is empty: show the app's
  /// "Credit payments" string.
  creditPayments,

  /// One `other_income[]` line, named by its category.
  otherIncome,
}

/// A line in the Total sales, Paid and payment-mode sheets. [amount] can be
/// negative (credit-category mode).
@immutable
class BreakdownLine {
  const BreakdownLine.category(this.name, this.amount)
    : kind = BreakdownLineKind.category;

  const BreakdownLine.creditPayments(this.amount)
    : kind = BreakdownLineKind.creditPayments,
      name = '';

  const BreakdownLine.otherIncome(this.name, this.amount)
    : kind = BreakdownLineKind.otherIncome;

  final BreakdownLineKind kind;
  final String name;
  final num amount;

  /// The text to print: [name], or [creditPayments] (the app's "Credit
  /// payments") for a loan-payments line.
  String label(String creditPayments) =>
      kind == BreakdownLineKind.creditPayments ? creditPayments : name;
}

/// What a Servers card row shows, worked out once per report.
///
/// By-items mode: [amount] = paid, meta "Credits {credits}", expanded
/// [lines] (categories, then Credit payments).
///
/// Credit-category mode: [amount] = to_hand_in (labelled "Paid"; red when
/// negative), meta "Sales {sales}", expanded Sales, − Credits, + Credit
/// payments (— when 0), Paid. [lines] is empty.
@immutable
class ServerRow {
  const ServerRow({
    required this.stats,
    required this.creditMode,
    required this.amount,
    required this.credits,
    required this.sales,
    required this.lines,
  });

  final ServerStats stats;
  final bool creditMode;
  final num amount;

  /// `servers[].credit`, or (by-items mode, where the API sends none) the
  /// sum of `credit_holders[].credits[]` given by this server's name.
  final num credits;

  /// Credit-category mode: `servers[].sales` (0 when absent).
  final num sales;
  final List<BreakdownLine> lines;

  String get name => stats.name;

  /// Credit payments taken in (`servers[].loans`).
  num get loans => stats.loans;

  bool get loansIsZero => _isZero(stats.loans);

  bool get amountIsNegative => amount <= -_epsilon;
}

/// GET /core/report/daily-report → `data.daily_report`. Every list can be
/// empty and every credit-category field absent. The getters below are
/// Home's bindings (owner's answers of 30/11 and the critic's points).
@immutable
class DailyReport {
  DailyReport({
    this.startDate,
    this.endDate,
    this.creditCategory,
    this.totals = const ReportTotals(),
    this.categories = const [],
    this.servers = const [],
    this.ledgers = const [],
    this.otherIncome = const [],
    this.creditHolders = const [],
  });

  factory DailyReport.fromJson(JsonMap json) {
    final creditCategory = json['credit_category'];
    return DailyReport(
      startDate: parseIsoDate(json['start_date']),
      endDate: parseIsoDate(json['end_date']),
      creditCategory: creditCategory is String && creditCategory.isNotEmpty
          ? creditCategory
          : null,
      totals: ReportTotals.fromJson(asJsonMap(json['totals'])),
      categories: _list(json['categories'], ReportCategory.fromJson),
      servers: _list(json['servers'], ServerStats.fromJson),
      ledgers: _list(json['ledgers'], LedgerStats.fromJson),
      otherIncome: _list(json['other_income'], ReportShare.fromJson),
      creditHolders: _list(json['credit_holders'], CreditHolder.fromJson),
    );
  }

  /// The range the server used, after defaulting and swapping.
  final DateTime? startDate;
  final DateTime? endDate;

  /// Present only when the business has a credit category: switches the
  /// whole report into credit-category mode.
  final String? creditCategory;
  final ReportTotals totals;
  final List<ReportCategory> categories;
  final List<ServerStats> servers;
  final List<LedgerStats> ledgers;
  final List<ReportShare> otherIncome;
  final List<CreditHolder> creditHolders;

  bool get creditMode => creditCategory != null;

  // ---- The four figures ----

  /// `totals.total ?? totals.sales`: sales plus other income, the portal's
  /// number, under the label "Total sales" (owner, 30/11).
  num get totalSales => totals.total ?? totals.sales;

  num get paid => totals.paidWithLoans;

  num get credits => totals.credit;

  num get creditPayments => totals.loanPayments;

  // ---- Breakdown sheets (API order everywhere) ----

  /// Categories with sales, then the other-income lines.
  late final List<BreakdownLine> totalSalesLines = List.unmodifiable([
    for (final c in categories)
      if (_isPositive(c.sales)) BreakdownLine.category(c.name, c.sales),
    ..._otherIncomeLines,
  ]);

  /// By-items mode: categories with money paid, then Credit payments, then
  /// the other-income lines. Credit-category mode: categories with a
  /// non-zero paid_with_loans (can be negative), then other income.
  late final List<BreakdownLine> paidLines = List.unmodifiable([
    ...creditMode ? _creditModePaidLines : _byItemsPaidLines,
    ..._otherIncomeLines,
  ]);

  List<BreakdownLine> get _byItemsPaidLines => [
    for (final c in categories)
      if (_isPositive(c.paid)) BreakdownLine.category(c.name, c.paid),
    if (_isPositive(totals.loanPayments))
      BreakdownLine.creditPayments(totals.loanPayments),
  ];

  List<BreakdownLine> get _creditModePaidLines => [
    for (final c in categories)
      if (!_isZero(c.paidWithLoans ?? 0))
        BreakdownLine.category(c.name, c.paidWithLoans!),
  ];

  List<BreakdownLine> get _otherIncomeLines => [
    for (final line in otherIncome)
      if (!_isZero(line.amount))
        BreakdownLine.otherIncome(line.name, line.amount),
  ];

  /// A payment mode's categories with money in them; the server's
  /// "Recouvrement" share becomes the Credit payments line. Always empty in
  /// credit-category mode (the sheet then shows the total only).
  List<BreakdownLine> ledgerLines(LedgerStats ledger) => [
    for (final share in ledger.categories)
      if (_isPositive(share.amount))
        _isRecouvrement(share.name)
            ? BreakdownLine.creditPayments(share.amount)
            : BreakdownLine.category(share.name, share.amount),
  ];

  // ---- Chevrons: a figure opens its sheet only when it has lines ----

  bool get totalSalesHasSheet => totalSalesLines.isNotEmpty;

  bool get paidHasSheet => paidLines.isNotEmpty;

  bool get creditsHasSheet => creditHolders.isNotEmpty;

  /// Payment-mode rows keep their chevron in credit-category mode: the
  /// sheet then shows the period and total only (Specs).
  bool ledgerHasSheet(LedgerStats ledger) =>
      creditMode || ledgerLines(ledger).isNotEmpty;

  /// The row's "{share} of paid", as a fraction of the Paid figure; 0 when
  /// Paid is 0. Shares can add up past 100% by a hair (over-paid credit
  /// bills).
  double shareOfPaid(LedgerStats ledger) =>
      shareOf(ledger.amount, totals.paidWithLoans);

  // ---- Servers ----

  late final List<ServerRow> serverRows = List.unmodifiable(
    servers.map(_serverRow),
  );

  ServerRow _serverRow(ServerStats server) {
    if (creditMode) {
      return ServerRow(
        stats: server,
        creditMode: true,
        amount: server.toHandIn ?? server.paid + server.loans,
        credits: server.credit ?? _creditsGivenBy(server.name),
        sales: server.sales ?? 0,
        lines: const [],
      );
    }
    return ServerRow(
      stats: server,
      creditMode: false,
      amount: server.paid,
      credits: server.credit ?? _creditsGivenBy(server.name),
      sales: server.sales ?? 0,
      lines: List.unmodifiable([
        for (final share in server.categories)
          if (_isPositive(share.amount))
            BreakdownLine.category(share.name, share.amount),
        if (_isPositive(server.loans))
          BreakdownLine.creditPayments(server.loans),
      ]),
    );
  }

  /// Credit holders name the server with the same rule as `servers[].name`,
  /// so this is the same "still owed" money (two servers with one full name
  /// would merge).
  late final Map<String, num> _creditsByServer = () {
    final sums = <String, num>{};
    for (final holder in creditHolders) {
      for (final credit in holder.credits) {
        sums[credit.server] = (sums[credit.server] ?? 0) + credit.amount;
      }
    }
    return sums;
  }();

  num _creditsGivenBy(String server) => _creditsByServer[server] ?? 0;

  // ---- Empty card ----

  /// Nothing at all was recorded in the period: every total is zero and
  /// there is no server, payment mode, credit or other income. Shows the
  /// empty card (owner, 30/11). A night with only credit payments or other
  /// income still has payment modes, so it keeps its sections, with the
  /// muted "No sales recorded in this period" line under Servers.
  bool get isEmpty =>
      totals.isZero &&
      servers.isEmpty &&
      ledgers.isEmpty &&
      creditHolders.isEmpty &&
      otherIncome.every((line) => _isZero(line.amount));

  static bool _isRecouvrement(String name) =>
      name.trim().toLowerCase() == 'recouvrement';
}

/// One out-of-stock product. A variant that keeps its own stock is named by
/// the variant only. No quantity is sent.
@immutable
class StockAlert {
  const StockAlert({
    required this.product,
    required this.productId,
    required this.productCode,
    this.productVariantId,
    this.productImage,
  });

  factory StockAlert.fromJson(JsonMap json) {
    String? optional(Object? value) =>
        value is String && value.trim().isNotEmpty ? value.trim() : null;
    return StockAlert(
      product: _text(json['product']),
      productId: _text(json['productId']),
      productCode: _text(json['productCode']),
      productVariantId: optional(json['productVariantId']),
      productImage: optional(json['productImage']),
    );
  }

  final String product;
  final String productId;
  final String productCode;

  /// Absent for simple products (and parents listed for a derived variant).
  final String? productVariantId;

  /// The stored URL as uploaded, absent when none.
  final String? productImage;

  /// De-duplicates rows across pages (ties have no fixed order), as the
  /// portal does: `productId-productVariantId|0`.
  String get key => '$productId-${productVariantId ?? 0}';
}
