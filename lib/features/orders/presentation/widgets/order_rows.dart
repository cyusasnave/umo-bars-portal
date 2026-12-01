import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/record_row.dart';
import 'package:umo_bars_portal/features/orders/data/orders_models.dart';
import 'package:umo_bars_portal/features/orders/domain/order_labels.dart';
import 'package:umo_bars_portal/features/orders/domain/settlement.dart';

/// Canvas 3 status pairs: green #166534 on #F0FDF4, amber #92400E on
/// #FFFBEB, red #B91C1C on #FEF2F2, blue #1D4ED8 on #EFF6FF.
ChipTone chipToneOf(OrderChipTone tone) => switch (tone) {
  OrderChipTone.success => ChipTone.successSoft,
  OrderChipTone.caution => ChipTone.caution,
  OrderChipTone.danger => ChipTone.danger,
  OrderChipTone.info => ChipTone.info,
};

/// An Open tab: "Kalisa’s table · RWF 14,500", "No. SD-1058 · Jean · 6
/// items", no chip.
class OpenOrderRow extends StatelessWidget {
  const OpenOrderRow({
    super.key,
    required this.draft,
    required this.today,
    required this.currency,
    required this.onTap,
  });

  final SaleDraft draft;

  /// The business date T; rows from before it get the Earlier day mark.
  final DateTime? today;
  final String currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final meta = openRowMeta(l10n, draft);
    return _OrderRow(
      title: draftRowTitle(l10n, draft),
      meta: meta,
      spokenMeta: meta,
      amount: formatMoney(draft.totalAmount, currency: currency),
      businessDate: draft.businessDate,
      today: today,
      onTap: onTap,
    );
  }
}

/// A Paid bill: the amount handed over, the modes, Credit and "+ Loan
/// payment" once declared, and the Declared / Not declared chip.
class PaidOrderRow extends StatelessWidget {
  const PaidOrderRow({
    super.key,
    required this.draft,
    required this.today,
    required this.currency,
    required this.onTap,
  });

  final SaleDraft draft;
  final DateTime? today;
  final String currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _OrderRow(
      title: draftRowTitle(l10n, draft),
      meta: paidRowMeta(l10n, draft),
      spokenMeta: paidRowMeta(l10n, draft, spoken: true),
      amount: formatMoney(settlementOf(draft).handedOver, currency: currency),
      chip: declaredChip(draft),
      businessDate: draft.businessDate,
      today: today,
      onTap: onTap,
    );
  }
}

/// A Closed sale: "Sale SV-1047 · Eric · Credit" or its modes, and the
/// credit status chip, else the return chip.
class ClosedSaleRow extends StatelessWidget {
  const ClosedSaleRow({
    super.key,
    required this.sale,
    required this.today,
    required this.currency,
    required this.onTap,
  });

  final Sale sale;
  final DateTime? today;
  final String currency;

  /// Null when the sale has no id to open (no chevron).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final meta = closedRowMeta(l10n, sale);
    return _OrderRow(
      title: saleRowTitle(l10n, sale),
      meta: meta,
      spokenMeta: meta,
      amount: formatMoney(sale.amount, currency: currency),
      chip: closedRowChip(sale),
      businessDate: sale.date,
      today: today,
      onTap: onTap,
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({
    required this.title,
    required this.meta,
    required this.spokenMeta,
    required this.amount,
    required this.businessDate,
    required this.today,
    required this.onTap,
    this.chip,
  });

  final String title;
  final String meta;

  /// [meta] as read aloud ("+ Loan payment" → "plus loan payment").
  final String spokenMeta;
  final String amount;
  final OrderChip? chip;
  final DateTime? businessDate;
  final DateTime? today;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = today;
    String? earlierDay;
    if (t != null && isEarlier(businessDate, t)) {
      earlierDay = UmoDateFormat(l10n, currentYear: t.year).day(businessDate!);
    }
    final chipLabel = chip?.label(l10n);
    return RecordRow(
      title: title,
      amount: amount,
      meta: meta.isEmpty ? null : meta,
      chip: chip == null
          ? null
          : StatusChip(label: chipLabel!, tone: chipToneOf(chip!.tone)),
      chipLabel: chipLabel,
      earlier: earlierDay == null ? null : l10n.ordersEarlierDayOn(earlierDay),
      onTap: onTap,
      semanticLabel: [
        title,
        if (spokenMeta.isNotEmpty) spokenMeta,
        amount,
        ?chipLabel,
        if (earlierDay != null) l10n.ordersEarlierDayA11y(earlierDay),
      ].join(', '),
    );
  }
}
