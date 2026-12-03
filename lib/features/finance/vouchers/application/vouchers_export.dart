import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/export/export_fetch.dart';
import 'package:umo_bars_portal/core/export/export_sheet.dart';
import 'package:umo_bars_portal/core/export/export_table.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_models.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_repository.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';
import 'package:umo_bars_portal/features/finance/vouchers/application/voucher_lists.dart';

/// Exports [kind]'s list as it shows (period, search, filters) through the
/// export sheet: "Export payments made", "5 payments · This month ·
/// filtered · “rent”", then PDF, Excel or CSV of every row, 200 a page.
/// Does nothing without EXPORT or while the list has no rows.
///
/// Columns (the portal's table): No, Date, Payment for / Payment from /
/// From account, Payment mode / To account, Amount. File named after the
/// list ("Payments made").
Future<void> exportVouchers(
  BuildContext context,
  WidgetRef ref,
  VoucherKind kind,
) async {
  if (ref.read(allowsProvider(kind.gates.export)) != true) return;
  final state = ref.read(voucherListProvider(kind));
  if (state.page == null || state.isEmpty || state.dimmed) return;

  final l10n = context.l10n;
  final repo = ref.read(voucherRepositoryProvider);
  final today = ref.read(businessDateProvider);
  final query = state.query;
  final f = UmoDateFormat(
    l10n,
    currentYear: today?.year ?? DateTime.now().year,
  );
  final period = query.period;
  final subtitle = [
    if (state.total case final total?) kind.count(l10n, total),
    if (period != null) period.name(f) ?? period.span(f),
    if (!query.filters.isEmpty) l10n.finExportFiltered,
    if (query.search.isNotEmpty) l10n.finExportSearch(query.search),
  ].join(' · ');

  await showExportSheet(
    context,
    title: kind.exportTitle(l10n),
    subtitle: subtitle,
    build: (cancelToken) async {
      final vouchers = await fetchAllPages<Voucher>(
        (page, size, cancel) => repo.list(
          kind,
          query.params(page: page, size: size),
          cancelToken: cancel,
        ),
        cancelToken: cancelToken,
        idOf: (v) => v.id.isEmpty ? null : v.id,
      );
      return _table(l10n, kind, vouchers);
    },
  );
}

const _none = '-';

String _text(String? value) {
  final text = value?.trim() ?? '';
  return text.isEmpty ? _none : text;
}

ExportTable _table(
  AppLocalizations l10n,
  VoucherKind kind,
  List<Voucher> vouchers,
) => ExportTable(
  title: kind.listTitle(l10n),
  headers: kind.exportHeaders(l10n),
  moneyColumns: const {4},
  rows: [
    for (final v in vouchers)
      [
        _text(v.no),
        v.date == null ? _none : isoDate(v.date!),
        _text(v.ledger),
        _text(v.account),
        exportNumber(v.amount),
      ],
  ],
);
