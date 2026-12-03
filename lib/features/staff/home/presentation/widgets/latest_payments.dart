import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/features/staff/home/application/staff_home_controller.dart';
import 'package:umo_bars_portal/features/staff/home/presentation/widgets/home_rows.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_dates.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_text.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/status_tones.dart';

/// Latest payments: the 4 newest, titled by customer code (owner decision
/// 1), amounts in their own currency, the status chip. No method (it needs
/// each customer's details) and no See all (there is no payments screen).
/// Hidden when there are no payments.
class StaffLatestPaymentsSection extends StatelessWidget {
  const StaffLatestPaymentsSection({
    super.key,
    required this.payments,
    required this.currencyCodes,
    required this.onRetry,
  });

  /// Null: the list failed.
  final List<StaffLatestPayment>? payments;
  final Map<String, String> currencyCodes;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final payments = this.payments;
    if (payments != null && payments.isEmpty) return const SizedBox.shrink();
    return StaffHomeSection(
      title: context.l10n.staffHomeLatestPayments,
      child: payments == null
          ? StaffSectionRetry(onRetry: onRetry)
          : StaffRowsCard(
              children: [
                for (final p in payments)
                  _PaymentRow(item: p, currencyCodes: currencyCodes),
              ],
            ),
    );
  }
}

/// Not tappable (padding 12 10 12 16, gap 3): code and amount, then
/// '{PAY-0451} · {Tue 24/11}' (14/19) with the status chip at the right.
class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.item, required this.currencyCodes});

  final StaffLatestPayment item;
  final Map<String, String> currencyCodes;

  @override
  Widget build(BuildContext context) {
    final payment = item.payment;
    final code = item.code;
    final title = code ?? payment.paymentNumber;
    final amount = staffMoney(
      payment.amount,
      payment.currencyIn(currencyCodes),
    );
    final at = payment.paymentDate;
    final meta = [
      if (code != null && payment.paymentNumber.isNotEmpty)
        payment.paymentNumber,
      if (at != null) staffDateFormat(context).day(at),
    ].join(' · ');
    final status = enumLabel(payment.statusName);
    final metaStyle = UmoType.hint.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Semantics(
      container: true,
      label: [
        title,
        amount,
        if (meta.isNotEmpty) meta,
        if (status.isNotEmpty) status,
      ].join(', '),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 3,
          children: [
            StaffDLine(
              title: Text(title, style: staffRowTitle),
              trailing: Text(amount, style: UmoType.amount, softWrap: false),
            ),
            StaffDLine(
              title: Text(meta, style: metaStyle),
              trailing: status.isEmpty
                  ? const SizedBox.shrink()
                  : StatusChip(
                      label: status,
                      tone: staffStatusTone(payment.statusName),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
