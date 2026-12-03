import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/record_row.dart';
import 'package:umo_bars_portal/features/reports/lists/data/business_loans_data.dart';
import 'package:umo_bars_portal/features/reports/lists/data/inventory_report_data.dart';
import 'package:umo_bars_portal/features/reports/shared/data/report_labels.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/rep_styles.dart';

final _quantity = NumberFormat('#,##0.###', 'en');

/// A quantity as the report shows it: up to 3 decimals and the API's unit
/// ("74 pc", "0.5 kg"); [sign] puts "+" or "−" (U+2212) in front. A
/// negative stock keeps its "−". No unit is printed when the API sent none.
String reportQuantityText(num quantity, String? unit, {String sign = ''}) {
  final figure = _quantity.format(quantity.abs());
  final minus = sign.isEmpty && quantity < 0 && figure != '0' ? '−' : '';
  final u = unit?.trim() ?? '';
  return '$sign$minus$figure${u.isEmpty ? '' : ' $u'}';
}

/// A movement's signed quantity: "+48 pc" in, "−12 pc" out, unsigned when
/// the type is unknown.
String movementQuantityLabel(InventoryMovement m) {
  final type = m.type?.trim().toUpperCase();
  final sign = switch (type) {
    'IN' => '+',
    'OUT' => '−',
    _ => '',
  };
  return reportQuantityText(m.quantity, m.unit, sign: sign);
}

/// "Sun 29/11 00:42" in local time (the year when it isn't [f]'s current
/// one); null without a date.
String? movementWhen(UmoDateFormat f, InventoryMovement m) {
  final date = m.date;
  return date == null ? null : '${f.day(date)} ${f.time(date)}';
}

/// Removes the 6 pt between RecordRow's chevron padding (10) and the boards'
/// 16 pt right edge on rows that open nothing.
Widget _plainRow(Widget row) =>
    Padding(padding: const EdgeInsetsDirectional.only(end: 6), child: row);

/// An inventory report row (ReportList ".orow", not tappable): the name
/// (wraps) and the signed quantity; "Sold · Sun 29/11 00:42" with the In
/// (green) or Out (orange) chip; "6009801230015 · Remaining 74 pc". Read as
/// one node: "Primus 72 cl, Out, minus 12 pc, Sold, Sun 29/11 00:42,
/// 6009801230015, Remaining 74 pc".
class InventoryMovementRow extends StatelessWidget {
  const InventoryMovementRow({
    super.key,
    required this.movement,
    required this.dates,
  });

  final InventoryMovement movement;
  final UmoDateFormat dates;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final m = movement;
    final quantity = movementQuantityLabel(m);
    final type = m.type?.trim().toUpperCase();
    final chipLabel = switch (type) {
      'IN' || 'OUT' => movementDirectionLabel(l10n, type),
      _ => null,
    };
    final operation = inventoryOperationLabel(l10n, m.operation);
    final when = movementWhen(dates, m);
    final meta = [if (operation.isNotEmpty) operation, ?when].join(' · ');
    final stock = reportQuantityText(m.remaining, m.unit);
    final detail = [?m.code, l10n.repRemaining(stock)].join(' · ');

    return _plainRow(
      RecordRow(
        title: m.name,
        amount: quantity,
        meta: meta.isEmpty ? null : meta,
        chip: chipLabel == null
            ? null
            : type == 'OUT'
            ? RepChip.outflow(chipLabel)
            : RepChip.inflow(chipLabel),
        detail: detail,
        semanticLabel: [
          m.name,
          ?chipLabel,
          spokenSignedText(l10n, quantity),
          if (operation.isNotEmpty) operation,
          ?when,
          ?m.code,
          l10n.repRemaining(spokenSignedText(l10n, stock)),
        ].join(', '),
      ),
    );
  }
}

/// A business loans row (not tappable): the ledger name exactly as the
/// portal shows it (owner, 2/12; it wraps) and the remaining loan; "Total
/// RWF 1,250,000 · Paid RWF 800,000". Read as "Accounts Payable, remaining
/// RWF 450,000, Total RWF 1,250,000, Paid RWF 800,000".
class BusinessLoanRow extends StatelessWidget {
  const BusinessLoanRow({
    super.key,
    required this.loan,
    required this.currency,
  });

  final BusinessLoan loan;

  /// The business currency, used when the row sends none.
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final code = loan.currencyCode ?? currency;
    final balance = formatMoney(loan.balance, currency: code);
    final total = formatMoney(loan.totalCredits, currency: code);
    final paid = formatMoney(loan.totalDebits, currency: code);
    return _plainRow(
      RecordRow(
        title: loan.ledgerName,
        amount: balance,
        meta: l10n.repBusinessLoanMeta(total, paid),
        semanticLabel: l10n.repBusinessLoanA11y(
          loan.ledgerName,
          spokenSignedText(l10n, balance),
          spokenSignedText(l10n, total),
          spokenSignedText(l10n, paid),
        ),
      ),
    );
  }
}
