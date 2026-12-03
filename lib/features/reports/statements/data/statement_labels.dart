import 'package:umo_bars_portal/core/l10n/generated/app_localizations.dart';

// The server's fixed group and line words, translated with the raw value as
// the fallback. Sub-category and ledger names are user data and stay as sent,
// except the fixed lines the server adds under Retained Earnings.

String _key(String? raw) =>
    (raw ?? '').trim().toUpperCase().replaceAll(RegExp(r'\s+'), ' ');

final _groupPattern = RegExp(
  r'^(CURRENT|NON CURRENT|OPERATING|NON OPERATING|DIRECT|INDIRECT|FIXED|'
  r'VARIABLE|INTANGIBLE|CONTINGENT|RESERVE) '
  r'(ASSETS|LIABILITIES|EQUITY|INCOME|EXPENSE)$',
);

/// A group's `group_category`: "Retained Earnings", "Uncategorized" and
/// `<Qualifier> <Category>` ("Current Assets", "Direct Expense"). Anything
/// else, such as the income statement's bare "FIXED", as sent.
String statementGroupLabel(AppLocalizations l10n, String? raw) {
  final key = _key(raw);
  switch (key) {
    case 'RETAINED EARNINGS':
      return l10n.repRetainedEarnings;
    case 'UNCATEGORIZED':
      return l10n.repUncategorized;
  }
  final match = _groupPattern.firstMatch(key);
  if (match == null) return raw?.trim() ?? '';
  final category = switch (match.group(2)) {
    'ASSETS' => l10n.repCatAssets,
    'LIABILITIES' => l10n.repCatLiabilities,
    'EQUITY' => l10n.repCatEquity,
    'INCOME' => l10n.repCatIncome,
    _ => l10n.repCatExpense,
  };
  return switch (match.group(1)) {
    'CURRENT' => l10n.repGroupCurrent(category),
    'NON CURRENT' => l10n.repGroupNonCurrent(category),
    'OPERATING' => l10n.repGroupOperating(category),
    'NON OPERATING' => l10n.repGroupNonOperating(category),
    'DIRECT' => l10n.repGroupDirect(category),
    'INDIRECT' => l10n.repGroupIndirect(category),
    'FIXED' => l10n.repGroupFixed(category),
    'VARIABLE' => l10n.repGroupVariable(category),
    'INTANGIBLE' => l10n.repGroupIntangible(category),
    'CONTINGENT' => l10n.repGroupContingent(category),
    _ => l10n.repGroupReserve(category),
  };
}

/// A sub-category or ledger name. Only under Retained Earnings ([groupRaw])
/// are "Accumulated Profit", "Accumulated Loss" and "Profit / Loss A/C" the
/// server's words; everywhere else, and on cash flow (null), names are shown
/// as sent.
String statementFixedLine(
  AppLocalizations l10n,
  String? raw, {
  required String? groupRaw,
}) {
  if (_key(groupRaw) == 'RETAINED EARNINGS') {
    switch (_key(raw)) {
      case 'ACCUMULATED PROFIT':
        return l10n.repAccumulatedProfit;
      case 'ACCUMULATED LOSS':
        return l10n.repAccumulatedLoss;
      case 'PROFIT / LOSS A/C':
        return l10n.repProfitLossAccount;
    }
  }
  return raw?.trim() ?? '';
}
