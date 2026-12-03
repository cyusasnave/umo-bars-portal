import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/export/export_fetch.dart';
import 'package:umo_bars_portal/core/export/export_sheet.dart';
import 'package:umo_bars_portal/core/export/export_table.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/features/finance/accounts/application/accounts_list.dart';
import 'package:umo_bars_portal/features/finance/accounts/data/accounts_requests.dart';

/// "Export financial accounts" (Canvas 5 AccExport): "16 accounts" (+ " ·
/// {group}", + the created dates, + " · “{search}”"), then PDF, Excel or
/// CSV of every row of the current search and filters, 200 a page. Columns
/// (portal): Code, Name, Group; codes stay text ("015"). File "Financial
/// accounts". Does nothing without EXPORT or while the list has no rows.
Future<void> exportAccounts(BuildContext context, WidgetRef ref) async {
  if (ref.read(allowsProvider(FinanceGates.accountExport)) != true) return;
  final state = ref.read(accountsListProvider);
  if (state.page == null || state.isEmpty || state.dimmed) return;

  final l10n = context.l10n;
  final repo = ref.read(accountsRepositoryProvider);
  final query = state.query;
  final filters = query.filters;
  final f = UmoDateFormat.of(context);
  final subtitle = [
    if (state.total case final total?) l10n.finAccountsCount(total),
    if (filters.group case final group?) group.name,
    if (filters.hasDates) filters.created!.label(f),
    if (query.search.isNotEmpty) l10n.finExportSearch(query.search),
  ].join(' · ');

  await showExportSheet(
    context,
    title: l10n.finExportFinancialAccounts,
    subtitle: subtitle,
    build: (cancelToken) async {
      final accounts = await fetchAllPages<FinancialAccount>(
        (page, size, cancel) => repo.page(
          query.params(page: page, size: size),
          cancelToken: cancel,
        ),
        cancelToken: cancelToken,
        idOf: (a) => a.id.isEmpty ? null : a.id,
      );
      return _table(l10n, accounts);
    },
  );
}

const _none = '-';

ExportTable _table(AppLocalizations l10n, List<FinancialAccount> accounts) =>
    ExportTable(
      title: l10n.finFinancialAccounts,
      headers: [
        l10n.finExportColCode,
        l10n.finExportColName,
        l10n.finExportColGroup,
      ],
      rows: [
        for (final a in accounts)
          [
            a.code ?? _none,
            a.name.isEmpty ? _none : a.name,
            a.group?.name ?? _none,
          ],
      ],
    );
