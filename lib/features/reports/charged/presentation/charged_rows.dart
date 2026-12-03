import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/phone.dart';
import 'package:umo_bars_portal/core/widgets/record_row.dart';
import 'package:umo_bars_portal/features/reports/shared/data/loan_charges_data.dart';

/// A client phone in the local format ("0722 610 445"); as sent when it
/// doesn't look like a Rwandan number.
String chargePhoneText(String phone) {
  final digits = normalizePhoneDigits(phone);
  return RegExp(r'^07\d{8}$').hasMatch(digits)
      ? formatPhoneDigits(digits)
      : phone.trim();
}

/// "Olivier Habimana · Table 4 · Sat 28/11": the server, the sale label and
/// the sale date, leaving out what is missing (portal filter(Boolean)).
String chargeMetaText(UmoDateFormat f, LoanCharge charge) => [
  ?charge.employeeName,
  charge.saleLabel,
  if (charge.voucherDate case final date?) f.day(date),
].join(' · ');

/// "Olivier Habimana · Table 4 · RWF 31,500": the revert sheet's summary.
String chargeSummaryText(LoanCharge charge, {required String currency}) => [
  ?charge.employeeName,
  charge.saleLabel,
  formatMoney(charge.amount, currency: currency),
].join(' · ');

/// "Charged Sun 29/11 · Paid RWF 2,000": the business day it was charged
/// (not `chargedOn`'s calendar day) and what was paid before, when any.
String? chargeDetailText(
  AppLocalizations l10n,
  UmoDateFormat f,
  LoanCharge charge, {
  required String currency,
}) {
  final parts = [
    if (charge.businessDate case final day?) l10n.repChargedOn(f.day(day)),
    if (charge.paidAmount > 0)
      l10n.repPaidAmount(formatMoney(charge.paidAmount, currency: currency)),
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

/// A charge in the Charged loans card (".orow"): the client (wraps) and the
/// amount charged; the server, sale label and sale date; then the 14/19
/// "Charged Sun 29/11 · Paid RWF 2,000" line; the chevron opens the
/// details. Read as "Jean-Paul Habimana, RWF 31,500 charged to Olivier
/// Habimana. Details".
///
/// With [leaving] (reverted from the Active tab) the row fades and its
/// height closes in 250 ms, then [onLeft] runs; Reduce Motion skips the
/// animation.
class ChargedRow extends StatefulWidget {
  const ChargedRow({
    super.key,
    required this.charge,
    required this.format,
    required this.currency,
    required this.onTap,
    this.leaving = false,
    this.onLeft,
  });

  final LoanCharge charge;
  final UmoDateFormat format;
  final String currency;
  final VoidCallback onTap;
  final bool leaving;
  final VoidCallback? onLeft;

  @override
  State<ChargedRow> createState() => _ChargedRowState();
}

class _ChargedRowState extends State<ChargedRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _leave = AnimationController(
    vsync: this,
    duration: UmoMotion.close,
    value: 1,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _leave,
    curve: UmoMotion.easeIn.flipped,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeLeave();
  }

  @override
  void didUpdateWidget(ChargedRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeLeave();
  }

  void _maybeLeave() {
    if (!widget.leaving || _started) return;
    _started = true;
    if (UmoMotion.reduced(context)) {
      _leave.value = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) => _left());
      return;
    }
    _leave.reverse().whenComplete(_left);
  }

  void _left() {
    if (mounted) widget.onLeft?.call();
  }

  @override
  void dispose() {
    _leave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final charge = widget.charge;
    final f = widget.format;
    final amount = formatMoney(charge.amount, currency: widget.currency);
    Widget row = RecordRow(
      title: charge.clientName,
      amount: amount,
      meta: chargeMetaText(f, charge),
      detail: chargeDetailText(l10n, f, charge, currency: widget.currency),
      onTap: widget.onTap,
      semanticLabel: l10n.repChargedRowA11y(
        charge.clientName,
        amount,
        charge.employeeName ?? charge.saleLabel,
      ),
    );
    if (widget.leaving) {
      row = IgnorePointer(
        child: ExcludeSemantics(
          child: FadeTransition(
            opacity: _curve,
            child: SizeTransition(
              sizeFactor: _curve,
              alignment: Alignment.topCenter,
              child: row,
            ),
          ),
        ),
      );
    }
    return row;
  }
}
