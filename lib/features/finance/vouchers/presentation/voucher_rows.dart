import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/leaving_row.dart';
import 'package:umo_bars_portal/core/widgets/record_row.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_models.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_rules.dart';

/// Line 3 of a row: a payment made's particular names ("Olivier Habimana,
/// Diane Uwera +1 more"), otherwise the narration; null when there is none.
String? voucherSubLine(AppLocalizations l10n, Voucher v, VoucherKind kind) {
  if (kind == VoucherKind.payment) {
    final names = [
      for (final p in v.particulars)
        if (p.name.trim().isNotEmpty) p.name.trim(),
    ];
    if (names.length > 2) {
      return l10n.finParticularsMore(
        names.take(2).join(', '),
        names.length - 2,
      );
    }
    if (names.isNotEmpty) return names.join(', ');
  }
  return v.description;
}

/// A voucher in its list card (Canvas 5 ".orow"): who (the party for
/// credit-sale payments and other income, the ledger otherwise, "From →
/// To" for transfers) and the amount in full; "PV-26 · Sat 28/11 · Mobile
/// Money" (transfers without the account); the particulars or narration.
/// Everything wraps. Read as "Staff wages, PV-26, Sat 28/11, RWF 180,000,
/// Mobile Money, Olivier Habimana, Diane Uwera +1 more".
///
/// [leaving] fades and closes it (a delete); [fresh] washes it #DBEAFE and
/// fades that out over 1.2 s (a voucher just added, Canvas 9).
class VoucherRow extends StatelessWidget {
  const VoucherRow({
    super.key,
    required this.voucher,
    required this.kind,
    required this.today,
    required this.currency,
    required this.onTap,
    this.leaving = false,
    this.fresh = false,
  });

  final Voucher voucher;
  final VoucherKind kind;
  final DateTime? today;

  /// The business currency, for a voucher without its own.
  final String currency;
  final VoidCallback? onTap;
  final bool leaving;
  final bool fresh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final v = voucher;
    final day = v.date == null
        ? ''
        : UmoDateFormat.of(context, currentYear: today?.year).day(v.date!);
    final account = kind == VoucherKind.contra || v.account.isEmpty
        ? null
        : v.account;
    final meta = [
      if (v.no.isNotEmpty) v.no,
      if (day.isNotEmpty) day,
      ?account,
    ].join(' · ');
    final title = voucherTitle(v, kind);
    final amount = formatMoney(v.amount, currency: v.currency ?? currency);
    final sub = voucherSubLine(l10n, v, kind);
    Widget row = RecordRow(
      title: title,
      amount: amount,
      meta: meta.isEmpty ? null : meta,
      detail: sub,
      onTap: onTap,
      semanticLabel: [
        l10n.finVoucherRowA11y(title, v.no, day, amount),
        ?account,
        ?sub,
      ].join(', '),
    );
    if (fresh) row = _FreshWash(child: row);
    return LeavingRow(leaving: leaving, child: row);
  }
}

/// The new row's wash: #DBEAFE fading out (ease-out) over 1.2 s; none
/// under Reduce Motion.
class _FreshWash extends StatelessWidget {
  const _FreshWash({required this.child});

  static const _wash = Color(0xFFDBEAFE);
  static const _duration = Duration(milliseconds: 1200);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (UmoMotion.reduced(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: _duration,
      curve: Curves.easeOut,
      builder: (context, t, child) => DecoratedBox(
        decoration: BoxDecoration(color: _wash.withValues(alpha: t)),
        child: child,
      ),
      child: child,
    );
  }
}
