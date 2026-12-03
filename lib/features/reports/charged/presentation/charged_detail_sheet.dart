import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/reports/charged/presentation/charged_rows.dart';
import 'package:umo_bars_portal/features/reports/shared/data/loan_charges_data.dart';

/// Charged loan details (Canvas 6 ChargedDetail / ChargedReverted): the grey
/// sheet with the portal's rows in its order, read from the row (no call).
/// An active charge ends with "Revert charge" when [canRevert]; the sheet
/// then resolves to true. Null when dismissed.
Future<bool?> showChargedDetailSheet(
  BuildContext context, {
  required LoanCharge charge,
  required bool canRevert,
}) {
  final l10n = context.l10n;
  final revert = canRevert && !charge.reverted;
  return showUmoSheet<bool>(
    context,
    title: l10n.repChargedLoanDetails,
    grey: true,
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
    footerPadding: revert ? const EdgeInsets.fromLTRB(16, 8, 16, 34) : null,
    footer: revert
        ? Builder(
            builder: (context) => SizedBox(
              width: double.infinity,
              child: UmoDestructiveLink(
                icon: Symbols.undo_rounded,
                label: context.l10n.repRevertCharge,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
          )
        : null,
    child: ChargedDetails(charge: charge),
  );
}

/// The details card: Client, Phone number, Employee, Sale (the voucher
/// number), Sale date, Sale amount, Paid before charge, Amount charged,
/// Note, Charged by, Charged on, then Reverted by, Reverted on and Reason on
/// a reverted charge. "-" for every empty value; Charged by / Reverted by
/// are user ids shown as names (a short bar while the users load, "-" when
/// they fail or the user is gone). Instants are wall-clock business time.
class ChargedDetails extends ConsumerWidget {
  const ChargedDetails({super.key, required this.charge});

  final LoanCharge charge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = charge;
    final currency = ref.watch(currencyCodeProvider);
    final year = ref.watch(businessDateProvider)?.year ?? DateTime.now().year;
    final f = UmoDateFormat(l10n, currentYear: year);
    final users = ref.watch(employeesProvider);
    const none = '-';

    String money(num amount) => formatMoney(amount, currency: currency);
    String day(DateTime? d) => d == null ? none : f.day(d);
    String dayTime(DateTime? d) =>
        d == null ? none : '${f.day(d)} ${f.time(d)}';

    Widget user(String label, String? id) {
      if (id == null) return KeyValueRow(label: label, value: none);
      if (users.isLoading && !users.hasValue) {
        return _PendingValueRow(label: label);
      }
      final list = users.hasError ? null : users.value;
      final name = list?.where((u) => u.id == id).firstOrNull?.name;
      return KeyValueRow(label: label, value: name ?? none);
    }

    return DetailCard(
      children: [
        KeyValueRow(
          label: l10n.repDetailClient,
          value: c.clientName.isEmpty ? none : c.clientName,
        ),
        KeyValueRow(
          label: l10n.repDetailPhone,
          value: c.clientPhone == null ? none : chargePhoneText(c.clientPhone!),
        ),
        KeyValueRow(
          label: l10n.repDetailEmployee,
          value: c.employeeName ?? none,
        ),
        KeyValueRow(label: l10n.repDetailSale, value: c.voucherNo ?? none),
        KeyValueRow(label: l10n.repDetailSaleDate, value: day(c.voucherDate)),
        KeyValueRow(
          label: l10n.repDetailSaleAmount,
          value: money(c.saleAmount),
        ),
        KeyValueRow(
          label: l10n.repDetailPaidBefore,
          value: money(c.paidAmount),
        ),
        KeyValueRow(label: l10n.repDetailAmountCharged, value: money(c.amount)),
        KeyValueRow(label: l10n.repDetailNote, value: c.note ?? none),
        user(l10n.repDetailChargedBy, c.chargedBy),
        KeyValueRow(
          label: l10n.repDetailChargedOn,
          value: dayTime(c.chargedOn),
        ),
        if (c.reverted) ...[
          user(l10n.repDetailRevertedBy, c.revertedBy),
          KeyValueRow(
            label: l10n.repDetailRevertedOn,
            value: dayTime(c.revertedOn),
          ),
          KeyValueRow(
            label: l10n.repDetailReason,
            value: c.revertReason ?? none,
          ),
        ],
      ],
    );
  }
}

/// A ".kv" row whose value is still loading: the label, then a 96 pt bar
/// at the right on the text's line, or under the label at large text.
class _PendingValueRow extends StatelessWidget {
  const _PendingValueRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      style: UmoType.body.copyWith(color: UmoColors.textSecondary),
    );
    const bar = Skeleton(width: 96, height: 16);
    return Semantics(
      container: true,
      label: label,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: umoLargeText(context)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [text, bar],
              )
            : Row(
                spacing: 16,
                children: [
                  Expanded(child: text),
                  bar,
                ],
              ),
      ),
    );
  }
}
