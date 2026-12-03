import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';

/// A ledger group's `type`. Account sheets and the group filter show them in
/// [sections] order, under [sectionTitle].
enum LedgerGroupType {
  expense,
  income,
  equity,
  liability,
  asset,

  /// A type this app doesn't know yet: shown last.
  other;

  /// Expenses, Income, Equity, Liabilities, Assets (Canvas 5 Accounts).
  static const sections = [expense, income, equity, liability, asset, other];

  static LedgerGroupType? fromWire(Object? value) =>
      switch ('${value ?? ''}'.trim().toUpperCase()) {
        '' => null,
        'EXPENSE' => expense,
        'INCOME' => income,
        'EQUITY' => equity,
        'LIABILITY' => liability,
        'ASSET' => asset,
        _ => other,
      };

  /// The section header (drawn in capitals); null for [other], which goes
  /// last without a header of its own.
  String? sectionTitle(AppLocalizations l10n) => switch (this) {
    expense => l10n.finGroupTypeExpenses,
    income => l10n.finGroupTypeIncome,
    equity => l10n.finGroupTypeEquity,
    liability => l10n.finGroupTypeLiabilities,
    asset => l10n.finGroupTypeAssets,
    other => null,
  };
}

/// Which group list to read: every group (account sheet, group filter), the
/// money groups (`/account`: the six money-picker groups) or the others
/// (`/non-account`: Payment for / Payment from quick add). Inventory groups
/// (Stock In Hand) are always left out: their ledgers never show anywhere in
/// Finance.
enum LedgerGroupScope {
  all('/core/ledger-group'),
  account('/core/ledger-group/account'),
  nonAccount('/core/ledger-group/non-account');

  const LedgerGroupScope(this.path);

  final String path;
}

/// A ledger group (GET /core/ledger-group…): seeded, fixed and global.
/// Names are shown exactly as the server spells them.
@immutable
class LedgerGroup {
  const LedgerGroup({
    required this.id,
    required this.name,
    this.type,
    this.accountType,
    this.isInventoryGroup = false,
  });

  factory LedgerGroup.fromJson(JsonMap json) => LedgerGroup(
    id: json['id'] == null ? '' : '${json['id']}',
    name: '${json['name'] ?? ''}'.trim(),
    type: LedgerGroupType.fromWire(json['type']),
    accountType: _upper(json['accountType']),
    isInventoryGroup:
        json['isInventoryGroup'] == true || json['inventoryGroup'] == true,
  );

  final String id;
  final String name;
  final LedgerGroupType? type;

  /// ACCOUNT_GROUP, NOT_ACCOUNT_GROUP or BOTH.
  final String? accountType;
  final bool isInventoryGroup;

  @override
  bool operator ==(Object other) =>
      other is LedgerGroup &&
      other.id == id &&
      other.name == name &&
      other.type == type &&
      other.accountType == accountType &&
      other.isInventoryGroup == isInventoryGroup;

  @override
  int get hashCode =>
      Object.hash(id, name, type, accountType, isInventoryGroup);
}

String? _upper(Object? value) {
  final text = '${value ?? ''}'.trim().toUpperCase();
  return text.isEmpty ? null : text;
}

/// The money pickers' section order (critic 43): Cash In Hand, Bank
/// Accounts, Deposits (Asset), Loans & Advances (Asset), Sundry Debtors,
/// Sundry Creditors; any other group after them.
const moneyGroupOrder = [
  'Cash In Hand',
  'Bank Accounts',
  'Deposits (Asset)',
  'Loans & Advances (Asset)',
  'Sundry Debtors',
  'Sundry Creditors',
];

/// Where [groupName] sits in [moneyGroupOrder]; unknown groups rank after
/// every known one (sort those A–Z among themselves).
int moneyGroupRank(String? groupName) {
  final i = moneyGroupOrder.indexOf(groupName ?? '');
  return i < 0 ? moneyGroupOrder.length : i;
}

/// Within each type section, the likeliest groups first (Canvas 5 Accounts
/// appRules); a group missing here goes at the end of its section, A–Z.
const _groupOrderByType = <LedgerGroupType, List<String>>{
  LedgerGroupType.expense: [
    'Indirect Expenses',
    'Direct Expenses',
    'Purchase Accounts',
  ],
  LedgerGroupType.income: [
    'Indirect Incomes',
    'Direct Incomes',
    'Sales Accounts',
  ],
  LedgerGroupType.equity: [
    'Capital Account',
    'Reserves & Surplus',
    'Retained Earnings',
  ],
  LedgerGroupType.liability: [
    'Current Liabilities',
    'Duties & Taxes',
    'Provisions',
    'Sundry Creditors',
    'Loans (Liability)',
    'Secured Loans',
    'Unsecured Loans',
    'Bank OD A/c',
    'Bank OCC A/c',
    'Branch / Divisions',
  ],
  LedgerGroupType.asset: [
    'Bank Accounts',
    'Cash In Hand',
    'Deposits (Asset)',
    'Loans & Advances (Asset)',
    'Sundry Debtors',
    'Fixed Assets',
    'Current Assets',
    'Investments',
    'Misc. Expenses (ASSET)',
  ],
};

int _byName(LedgerGroup a, LedgerGroup b) =>
    a.name.toLowerCase().compareTo(b.name.toLowerCase());

int _sectionCompare(LedgerGroup a, LedgerGroup b) {
  final ta = LedgerGroupType.sections.indexOf(a.type ?? LedgerGroupType.other);
  final tb = LedgerGroupType.sections.indexOf(b.type ?? LedgerGroupType.other);
  if (ta != tb) return ta.compareTo(tb);
  final order = _groupOrderByType[a.type] ?? const [];
  final ia = order.indexOf(a.name);
  final ib = order.indexOf(b.name);
  final ra = ia < 0 ? order.length : ia;
  final rb = ib < 0 ? order.length : ib;
  if (ra != rb) return ra.compareTo(rb);
  return _byName(a, b);
}

int _moneyCompare(LedgerGroup a, LedgerGroup b) {
  final ra = moneyGroupRank(a.name);
  final rb = moneyGroupRank(b.name);
  if (ra != rb) return ra.compareTo(rb);
  return _byName(a, b);
}

/// [groups] without inventory groups, in the fixed order for [scope]: the
/// money picker's order for [LedgerGroupScope.account], otherwise by type
/// section (Expenses, Income, Equity, Liabilities, Assets) and the likeliest
/// groups first within each.
List<LedgerGroup> sortLedgerGroups(
  Iterable<LedgerGroup> groups,
  LedgerGroupScope scope,
) {
  final seen = <String>{};
  final list = [
    for (final g in groups)
      if (!g.isInventoryGroup && g.id.isNotEmpty && g.name.isNotEmpty)
        if (seen.add(g.id)) g,
  ];
  list.sort(
    scope == LedgerGroupScope.account ? _moneyCompare : _sectionCompare,
  );
  return List.unmodifiable(list);
}
