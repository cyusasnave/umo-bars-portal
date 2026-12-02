import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/record_row.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/purchase_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/items_line.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/returned_state.dart';

/// "Sat 28/11" (the year added outside T's year), or empty without a date.
String purchaseDay(BuildContext context, DateTime? date, DateTime? today) {
  if (date == null) return '';
  return UmoDateFormat.of(context, currentYear: today?.year).day(date);
}

/// A pending purchase's when: the business-day word of its received date
/// with the time it was recorded: "Today 17:40", "Yesterday 21:10", else
/// "Wed 26/11 18:02". Until T is known no day is called Today.
String pendingWhen(BuildContext context, PurchaseDraft draft, DateTime? today) {
  final l10n = context.l10n;
  final date = draft.receivedDate;
  final time = draft.createdTime;
  final String? day;
  if (date == null) {
    day = null;
  } else if (today != null && isSameDay(date, today)) {
    day = l10n.periodToday;
  } else if (today != null && isSameDay(date, addDays(today, -1))) {
    day = l10n.periodYesterday;
  } else {
    day = purchaseDay(context, date, today);
  }
  return [?day, ?time].join(' ');
}

/// The sub line of a pending purchase: "Today 17:40 · recorded by Jean
/// Niyonzima", or the when alone without a recorder.
String pendingMeta(BuildContext context, PurchaseDraft draft, DateTime? today) {
  final when = pendingWhen(context, draft, today);
  final name = draft.creatorName;
  if (name == null) return when;
  return context.l10n.pendingRowMeta(when, name);
}

/// The amber Returned / Partially returned chip, or null.
StatusChip? returnedChip(BuildContext context, ReturnedState state) {
  final label = state.label(context.l10n);
  return label == null ? null : StatusChip(label: label, tone: state.tone);
}

/// A purchase in the Purchases card (Canvas 4 ".orow"): the supplier (wraps)
/// and the total; "PUV-45 · Sat 28/11 · Cash" with the return chip; the
/// items line; the chevron. Read as "Bralirwa Ltd, PUV-45, Sat 28/11, RWF
/// 79,200, Partially returned". With [leaving] it fades and closes in 250 ms
/// (a delete).
class PurchaseRow extends StatelessWidget {
  const PurchaseRow({
    super.key,
    required this.purchase,
    required this.today,
    required this.currency,
    required this.onTap,
    this.leaving = false,
  });

  final Purchase purchase;
  final DateTime? today;
  final String currency;
  final VoidCallback? onTap;
  final bool leaving;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = purchase;
    final day = purchaseDay(context, p.date, today);
    final meta = [
      if (p.no.isNotEmpty) p.no,
      if (day.isNotEmpty) day,
      ?p.account,
    ].join(' · ');
    final title = p.partyName ?? p.no;
    final amount = formatMoney(p.amount, currency: currency);
    final chip = returnedChip(context, purchaseReturnedState(p));
    final items = purchaseItemsLine(l10n, p);
    return LeavingRow(
      leaving: leaving,
      child: RecordRow(
        title: title,
        amount: amount,
        meta: meta.isEmpty ? null : meta,
        chip: chip,
        chipLabel: chip?.label,
        detail: items.isEmpty ? null : items,
        onTap: onTap,
        semanticLabel: [
          title,
          if (p.no.isNotEmpty && p.no != title) p.no,
          if (day.isNotEmpty) day,
          amount,
          ?chip?.label,
        ].join(', '),
      ),
    );
  }
}

/// A pending purchase in the Pending card: "PD-12" and the total; "Today
/// 17:40 · recorded by Jean Niyonzima"; the items line; the chevron. No
/// chip. With [leaving] it fades and closes in 250 ms (a discard).
class PendingRow extends StatelessWidget {
  const PendingRow({
    super.key,
    required this.draft,
    required this.today,
    required this.currency,
    required this.onTap,
    this.leaving = false,
  });

  final PurchaseDraft draft;
  final DateTime? today;
  final String currency;
  final VoidCallback? onTap;
  final bool leaving;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final when = pendingWhen(context, draft, today);
    final amount = formatMoney(draft.totalAmount, currency: currency);
    final items = draftItemsLine(l10n, draft);
    final meta = pendingMeta(context, draft, today);
    return LeavingRow(
      leaving: leaving,
      child: RecordRow(
        title: draft.referenceNo,
        amount: amount,
        meta: meta.isEmpty ? null : meta,
        detail: items.isEmpty ? null : items,
        onTap: onTap,
        semanticLabel: [
          draft.referenceNo,
          if (when.isNotEmpty) when,
          amount,
        ].join(', '),
      ),
    );
  }
}

/// A list row that fades and closes its height in 250 ms (ease-in) once
/// [leaving] turns true, then stays closed; Reduce Motion closes at once.
class LeavingRow extends StatefulWidget {
  const LeavingRow({super.key, required this.leaving, required this.child});

  final bool leaving;
  final Widget child;

  @override
  State<LeavingRow> createState() => _LeavingRowState();
}

class _LeavingRowState extends State<LeavingRow>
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(LeavingRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (!widget.leaving) {
      _leave.value = 1;
      return;
    }
    if (_leave.status == AnimationStatus.reverse || _leave.value == 0) return;
    if (UmoMotion.reduced(context)) {
      _leave.value = 0;
    } else {
      _leave.reverse();
    }
  }

  @override
  void dispose() {
    _leave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.leaving) return widget.child;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: _curve,
          child: SizeTransition(
            sizeFactor: _curve,
            alignment: Alignment.topCenter,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
