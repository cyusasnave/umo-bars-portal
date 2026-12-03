import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/ledger/ledger_models.dart';
import 'package:umo_bars_portal/core/ledger/new_account_sheet.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/text.dart';
import 'package:umo_bars_portal/core/widgets/picker_sheet.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';

/// The Payment mode, From account and To account picker (Canvas 5
/// FormAccountPicker), titled [title] (the field's label): every money
/// account with its balance read again from the server on each opening,
/// in sections Cash In Hand, Bank Accounts, Deposits (Asset), Loans &
/// Advances (Asset), Sundry Debtors, Sundry Creditors, then any other group
/// A–Z; rows by code, "Cash" over "Balance RWF 420,000" (a negative balance
/// in red, spoken "minus"). Searched on the phone by name and code.
///
/// With CREATE on Financial accounts the pinned "New account" opens the New
/// account sheet with the money groups in its place; the account created
/// there (balance 0) is the pick, and closing it brings the picker back.
///
/// Resolves to the tapped account (its balance is the one just read), or
/// null when dismissed or when the business changes.
Future<LedgerAccount?> showMoneyAccountPicker(
  BuildContext context, {
  required String title,
  LedgerAccount? selected,
}) {
  final l10n = context.l10n;
  final container = ProviderScope.containerOf(context, listen: false);
  final currency = container.read(currencyCodeProvider);
  String money(LedgerAccount a) => formatMoney(a.balance, currency: currency);
  return _withNewAccount(
    context,
    scope: LedgerGroupScope.account,
    picker: (footer) => showPickerSheet<LedgerAccount>(
      context,
      title: title,
      searchPlaceholder: l10n.searchAccounts,
      loadAll: (cancel) async => _byCode(
        await container
            .read(lookupRepositoryProvider)
            .ledgerAccounts(cancelToken: cancel),
      ),
      matches: (a, query) => matchesSearch(query, [a.name, a.code]),
      titleOf: (a) => a.name,
      subtitleOf: (a) => l10n.finBalance(money(a)),
      subtitleColorOf: (a) => a.balance.round() < 0 ? UmoColors.danger : null,
      subtitleSemanticsOf: (a) =>
          l10n.finBalance(spokenSignedText(l10n, money(a))),
      groupOf: (a) => a.groupName,
      groupOrder: _moneyGroupCompare,
      isSelected: (a) => a.id == selected?.id,
      idOf: (a) => a.id,
      emptyTitle: l10n.finNoAccountsYet,
      footerAction: footer,
    ),
  );
}

/// The Payment for / Payment from picker (Canvas 5 FormLedgerPicker) of
/// [kind] (payments made or received; transfers use
/// [showMoneyAccountPicker]): the ledgers read again on each opening, no
/// balances, in sections led by the kind's likeliest groups
/// ([ledgerGroupOrderOf]) then the others as the server lists them; rows by
/// code, "Kitchen supplies" over "Code 029". Searched by name and code.
///
/// "New account" works as in [showMoneyAccountPicker], with the
/// non-account groups (the kind's likeliest first).
Future<LedgerAccount?> showLedgerPicker(
  BuildContext context, {
  required VoucherKind kind,
  LedgerAccount? selected,
}) {
  assert(!kind.ledgerIsMoneyAccount, 'Transfers pick money accounts.');
  final l10n = context.l10n;
  final container = ProviderScope.containerOf(context, listen: false);
  final order = ledgerGroupOrderOf(kind);
  return _withNewAccount(
    context,
    scope: LedgerGroupScope.nonAccount,
    preferredGroups: order,
    picker: (footer) => showPickerSheet<LedgerAccount>(
      context,
      title: kind.ledgerLabel(l10n),
      searchPlaceholder: l10n.finSearchLedgers,
      loadAll: (cancel) async => _byCode(
        await container
            .read(lookupRepositoryProvider)
            .ledgers(cancelToken: cancel),
      ),
      matches: (a, query) => matchesSearch(query, [a.name, a.code]),
      titleOf: (a) => a.name,
      subtitleOf: (a) => a.code == null ? null : l10n.finCodeLine(a.code!),
      groupOf: (a) => a.groupName,
      groupOrder: (a, b) => _rank(order, a) - _rank(order, b),
      isSelected: (a) => a.id == selected?.id,
      idOf: (a) => a.id,
      emptyTitle: l10n.finNoAccountsYet,
      footerAction: footer,
    ),
  );
}

/// A ledger filter's pick: [name] null for "Any ledger".
typedef LedgerFilterPick = ({String? name});

/// The voucher filter's Payment for / Payment from list (Canvas 5
/// ListFilterLedger): "Any ledger" first (hidden while searching), then
/// every ledger name A–Z, searched by name and code; a check on
/// [selectedName] (or on "Any ledger" when it is null). No groups, no New
/// account. Open it from the filter's `runSheetFlow` step in place of the
/// filter sheet.
///
/// Resolves to the pick, or null when dismissed or when the business
/// changes.
Future<LedgerFilterPick?> showLedgerFilterPicker(
  BuildContext context, {
  required VoucherKind kind,
  String? selectedName,
}) {
  final l10n = context.l10n;
  final container = ProviderScope.containerOf(context, listen: false);
  const ({LedgerAccount? ledger}) any = (ledger: null);
  final selected = selectedName?.trim().toLowerCase();
  return showWhileSameBusiness(
    context,
    () => showPickerSheet<({LedgerAccount? ledger})>(
      context,
      title: kind.ledgerLabel(l10n),
      searchPlaceholder: l10n.finSearchLedgers,
      loadAll: (cancel) async {
        final ledgers = await container
            .read(lookupRepositoryProvider)
            .ledgers(cancelToken: cancel);
        final seen = <String>{};
        final named = [
          for (final l in ledgers)
            if (seen.add(l.name.toLowerCase())) l,
        ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        return [any, for (final l in named) (ledger: l)];
      },
      matches: (row, query) => switch (row.ledger) {
        null => query.trim().isEmpty,
        final l => matchesSearch(query, [l.name, l.code]),
      },
      titleOf: (row) => row.ledger?.name ?? l10n.finAnyLedger,
      isSelected: (row) => switch (row.ledger) {
        null => selected == null || selected.isEmpty,
        final l => l.name.toLowerCase() == selected,
      },
      emptyTitle: l10n.finNoAccountsYet,
    ),
  ).then((row) => row == null ? null : (name: row.ledger?.name));
}

/// The likeliest ledger groups of [kind] first (canvas kindTable
/// ledgerGroupOrder); empty for transfers.
List<String> ledgerGroupOrderOf(VoucherKind kind) => switch (kind) {
  VoucherKind.payment => const [
    'Indirect Expenses',
    'Direct Expenses',
    'Duties & Taxes',
    'Sundry Creditors',
    'Capital Account',
    'Fixed Assets',
  ],
  VoucherKind.receipt => const [
    'Indirect Incomes',
    'Capital Account',
    'Sundry Debtors',
    'Sales Accounts',
  ],
  VoucherKind.contra => const [],
};

/// Opens [picker] with the "New account" footer when the user may create
/// accounts. The footer closes the picker and opens the New account sheet;
/// the account created there is the result, and closing that sheet opens
/// the picker again (never a sheet over a sheet).
Future<LedgerAccount?> _withNewAccount(
  BuildContext context, {
  required LedgerGroupScope scope,
  List<String> preferredGroups = const [],
  required Future<LedgerAccount?> Function(
    PickerFooterAction<LedgerAccount>? footer,
  )
  picker,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final businessId = container.read(activeBusinessIdProvider);
  final canCreate =
      container.read(allowsCreateProvider(FinanceGates.newAccount)) == true;
  final l10n = context.l10n;
  while (true) {
    var wantsNew = false;
    final picked = await showWhileSameBusiness(
      context,
      () => picker(
        canCreate
            ? (
                label: l10n.newAccount,
                icon: Symbols.add_rounded,
                onTap: () async {
                  wantsNew = true;
                  return null;
                },
              )
            : null,
      ),
    );
    if (!wantsNew) return picked;
    if (!context.mounted ||
        container.read(activeBusinessIdProvider) != businessId) {
      return null;
    }
    final created = await showNewAccountSheet(
      context,
      scope: scope,
      preferredGroups: preferredGroups,
    );
    if (created != null) return created;
    if (!context.mounted ||
        container.read(activeBusinessIdProvider) != businessId) {
      return null;
    }
  }
}

/// Rows within a section by code (numeric codes as numbers), then name.
List<LedgerAccount> _byCode(List<LedgerAccount> accounts) {
  int compare(LedgerAccount a, LedgerAccount b) {
    final ca = a.code;
    final cb = b.code;
    if (ca != null && cb != null) {
      final na = int.tryParse(ca);
      final nb = int.tryParse(cb);
      final byCode = na != null && nb != null
          ? na.compareTo(nb)
          : ca.toLowerCase().compareTo(cb.toLowerCase());
      if (byCode != 0) return byCode;
    } else if (ca != cb) {
      return ca == null ? 1 : -1;
    }
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }

  return [...accounts]..sort(compare);
}

int _moneyGroupCompare(String a, String b) {
  final byRank = moneyGroupRank(a) - moneyGroupRank(b);
  if (byRank != 0) return byRank;
  // Groups outside the fixed order go A–Z.
  return moneyGroupRank(a) == moneyGroupOrder.length
      ? a.toLowerCase().compareTo(b.toLowerCase())
      : 0;
}

/// Where [group] sits in [order]; others after every listed one (they then
/// keep the server's order).
int _rank(List<String> order, String group) {
  final i = order.indexOf(group);
  return i < 0 ? order.length : i;
}
