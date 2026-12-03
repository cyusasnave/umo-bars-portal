import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/features/reports/shared/data/api_money.dart';

/// Which financial statement a `StatementScreen` shows.
enum StatementKind {
  /// GET /core/report/balance-sheet ("As of").
  balance('/core/report/balance-sheet', ['ASSETS', 'LIABILITIES', 'EQUITY']),

  /// GET /core/report/income-statement.
  income('/core/report/income-statement', ['INCOME', 'EXPENSE']),

  /// GET /core/report/cash-flow-statement.
  cashflow('/core/report/cash-flow-statement', [
    'CASH INFLOWS',
    'CASH OUTFLOWS',
  ]);

  const StatementKind(this.path, this.categoryOrder);

  final String path;

  /// The categories in the order the portal shows them (the server sends
  /// them in HashMap order); unknown ones follow in the order received.
  final List<String> categoryOrder;
}

String _text(Object? value) => value == null ? '' : '$value'.trim();

/// A ledger line: its name (user data) and amount, as the API wrote it.
@immutable
class StatementLine {
  const StatementLine({required this.name, required this.amount});

  final String name;
  final String amount;
}

/// A sub-category (a ledger group's name, user data) with its total and
/// lines.
@immutable
class StatementSubCategory {
  const StatementSubCategory({
    required this.name,
    required this.total,
    required this.lines,
  });

  final String name;
  final String total;
  final List<StatementLine> lines;
}

/// A group of a category ("Current Assets"), opening to its sub-categories.
/// Cash flow has no group level: its category holds one group with a null
/// [name] that is always open.
@immutable
class StatementGroup {
  const StatementGroup({
    required this.key,
    required this.name,
    required this.total,
    required this.subs,
  });

  /// "{category}|{group}": the open state's key.
  final String key;

  /// The server's words ("Current Assets", "Retained Earnings"); null for
  /// cash flow's headless group.
  final String? name;
  final String total;
  final List<StatementSubCategory> subs;

  bool get headless => name == null;

  /// The income statement's zero groups have nothing to open (critic 17).
  bool get expandable => !headless && subs.isNotEmpty;
}

/// A category card ("Assets", "Income", "Cash Inflows") with its total.
@immutable
class StatementCategory {
  const StatementCategory({
    required this.name,
    required this.total,
    required this.groups,
  });

  /// The server's English word; shown through `statementLabel`.
  final String name;
  final String total;
  final List<StatementGroup> groups;
}

/// A result row (category ''): "Gross Profit", "Net Decrease in Cash"…
@immutable
class StatementResult {
  const StatementResult({required this.label, required this.total});

  final String label;
  final String total;
}

/// One statement as the API sent it, for the business it was fetched for.
@immutable
class StatementData {
  const StatementData({
    required this.kind,
    required this.businessId,
    required this.categories,
    required this.results,
    this.totalAssets,
    this.liabilitiesPlusEquity,
  });

  final StatementKind kind;
  final String businessId;
  final List<StatementCategory> categories;
  final List<StatementResult> results;

  /// Balance sheet only: the Assets total as sent, and Liabilities + Equity
  /// added up and written back in the API's style (the portal's own sum).
  final String? totalAssets;
  final String? liabilitiesPlusEquity;

  /// `data: []` (no active business), or no ledger line with a non-zero
  /// amount: the income statement's zero groups and the balance sheet's
  /// seeded groups with its "Profit / Loss A/C RWF 0" line come back even
  /// for an empty period.
  bool get isEmpty => categories.every(
    (c) => c.groups.every(
      (g) =>
          g.subs.every((s) => s.lines.every((l) => isZeroApiAmount(l.amount))),
    ),
  );

  /// Every group that opens ("category|group").
  Iterable<String> get expandableKeys => [
    for (final c in categories)
      for (final g in c.groups)
        if (g.expandable) g.key,
  ];
}

/// GET [StatementKind.path] with [query] (see `StatementQuery.toQuery`).
/// The body is `{message, data: [...]}` with every amount pre-formatted;
/// [fallbackCurrency] writes a bare number (cash flow's numeric 0) when no
/// sibling amount carries a code.
class StatementRequest extends ApiRequest<StatementData> {
  StatementRequest({
    required StatementKind kind,
    required Map<String, String> query,
    required String businessId,
    required String fallbackCurrency,
    super.cancelToken,
  }) : super(
         path: kind.path,
         method: HttpMethod.get,
         queryParameters: query,
         decoder: (body) => decodeStatement(
           body,
           kind: kind,
           businessId: businessId,
           fallbackCurrency: fallbackCurrency,
         ),
       );
}

/// Reads a statement body: categories (objects with a non-empty `category`)
/// in [StatementKind.categoryOrder], their groups in JSON key order (a list
/// on cash flow: one headless group), results (category '') in the order
/// received.
StatementData decodeStatement(
  Object? body, {
  required StatementKind kind,
  required String businessId,
  required String fallbackCurrency,
}) {
  final data = envelopeData(body);
  final items = data is List ? data : const <Object?>[];
  final code = _firstCode(items);
  String show(Object? value) =>
      apiDisplayAmount(value, currency: code ?? fallbackCurrency);

  final categories = <(int, int, StatementCategory, Object?)>[];
  final results = <StatementResult>[];
  for (final (index, item) in items.indexed) {
    final json = asJsonMap(item);
    final name = _text(json['category']);
    if (name.isEmpty) {
      results.add(
        StatementResult(
          label: _text(json['group_category']),
          total: show(json['total']),
        ),
      );
      continue;
    }
    final rank = kind.categoryOrder.indexOf(name.toUpperCase());
    categories.add((
      rank < 0 ? kind.categoryOrder.length : rank,
      index,
      StatementCategory(
        name: name,
        total: show(json['total']),
        groups: _groups(name, json['details'], show),
      ),
      json['total'],
    ));
  }
  categories.sort((a, b) {
    final byRank = a.$1.compareTo(b.$1);
    return byRank != 0 ? byRank : a.$2.compareTo(b.$2);
  });

  String? totalAssets;
  String? lPlusE;
  if (kind == StatementKind.balance && categories.isNotEmpty) {
    Object? rawOf(String upper) {
      for (final c in categories) {
        if (c.$3.name.toUpperCase() == upper) return c.$4;
      }
      return null;
    }

    totalAssets = show(rawOf('ASSETS'));
    lPlusE = apiMoneyText(
      apiMoneyNumber(rawOf('LIABILITIES')) + apiMoneyNumber(rawOf('EQUITY')),
      currency: code,
    );
  }

  return StatementData(
    kind: kind,
    businessId: businessId,
    categories: [for (final c in categories) c.$3],
    results: results,
    totalAssets: totalAssets,
    liabilitiesPlusEquity: lPlusE,
  );
}

List<StatementGroup> _groups(
  String category,
  Object? details,
  String Function(Object?) show,
) {
  if (details is List) {
    if (details.isEmpty) return const [];
    return [
      StatementGroup(
        key: '$category|',
        name: null,
        total: '',
        subs: _subs(details, show),
      ),
    ];
  }
  if (details is! Map) return const [];
  return [
    for (final entry in details.entries)
      () {
        final json = asJsonMap(entry.value);
        final name = _text(json['group_category']).isEmpty
            ? _text(entry.key)
            : _text(json['group_category']);
        return StatementGroup(
          key: '$category|${entry.key}',
          name: name,
          total: show(json['total']),
          subs: _subs(json['sub_categories'], show),
        );
      }(),
  ];
}

List<StatementSubCategory> _subs(Object? list, String Function(Object?) show) {
  if (list is! List) return const [];
  return [
    for (final item in list)
      () {
        final json = asJsonMap(item);
        final ledgers = json['ledgers'];
        return StatementSubCategory(
          name: _text(json['sub_category']),
          total: show(json['total']),
          lines: [
            if (ledgers is List)
              for (final l in ledgers)
                StatementLine(
                  name: _text(asJsonMap(l)['ledger_name']),
                  amount: show(asJsonMap(l)['amount']),
                ),
          ],
        );
      }(),
  ];
}

/// The first currency code on any amount of the body.
String? _firstCode(Object? node) {
  if (node is List) {
    for (final item in node) {
      final code = _firstCode(item);
      if (code != null) return code;
    }
  } else if (node is Map) {
    for (final key in const ['total', 'amount']) {
      final code = apiCurrencyCode(node[key]);
      if (code != null) return code;
    }
    for (final value in node.values) {
      if (value is Map || value is List) {
        final code = _firstCode(value);
        if (code != null) return code;
      }
    }
  }
  return null;
}
