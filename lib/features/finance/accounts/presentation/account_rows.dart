import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/leaving_row.dart';
import 'package:umo_bars_portal/core/widgets/record_row.dart';
import 'package:umo_bars_portal/features/finance/accounts/data/accounts_requests.dart';

/// An account in the Financial accounts card (Canvas 5 .orow): the name
/// (17/22 500, wrapping) over "{group} · Code {code}" (15/20 #52525B
/// tabular, wrapping), and the chevron only when [onTap] opens the sheet.
/// Read as "{name}, {group}, code {code}. Edit" when [editable], without
/// "Edit" otherwise. A deleted row fades and closes ([leaving]).
class AccountRow extends StatelessWidget {
  const AccountRow({
    super.key,
    required this.account,
    required this.onTap,
    this.editable = false,
    this.leaving = false,
  });

  final FinancialAccount account;

  /// Null: a plain row with no chevron (no UPDATE, DELETE or activity).
  final VoidCallback? onTap;
  final bool editable;
  final bool leaving;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final group = account.group?.name;
    final code = account.code;
    final meta = switch ((group, code)) {
      (final g?, final c?) => l10n.finAccountRowMeta(g, c),
      (final g?, null) => g,
      (null, final c?) => c,
      _ => null,
    };
    final String label;
    if (group != null && code != null) {
      label = editable && onTap != null
          ? l10n.finAccountRowA11y(account.name, group, code)
          : l10n.finAccountRowPlainA11y(account.name, group, code);
    } else {
      label = [account.name, ?meta].join(', ');
    }
    return LeavingRow(
      leaving: leaving,
      child: RecordRow(
        title: account.name,
        meta: meta,
        onTap: onTap,
        semanticLabel: label,
      ),
    );
  }
}

/// "16 accounts" under the card: 13/18 #71717A tabular, centred, 2 pt above
/// and 8 pt below.
class AccountsCountLine extends StatelessWidget {
  const AccountsCountLine({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 8),
      child: Text(
        context.l10n.finAccountsCount(count),
        textAlign: TextAlign.center,
        style: UmoType.footnote.copyWith(color: UmoColors.textTertiary),
      ),
    );
  }
}
