import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/phone.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/controls/checkbox.dart';
import 'package:umo_bars_portal/core/widgets/figures.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/whole_words_text.dart';
import 'package:umo_bars_portal/features/reports/charge_form/application/charge_form_controller.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/rep_styles.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/report_states.dart';

/// The charge form's Loans section: "Loans ({ticked})" with Select all,
/// one checkbox row per loan in one card, then "Total to charge". Before
/// the choice is complete, after an empty answer, while the first answer
/// loads and when it fails, the card shows that state instead.
class ChargeLoanList extends StatelessWidget {
  const ChargeLoanList({
    super.key,
    required this.state,
    required this.today,
    required this.money,
    required this.onToggle,
    required this.onTickAll,
    required this.onRetry,
  });

  final ChargeFormState state;

  /// The business date: loan dates leave out the current year.
  final DateTime today;
  final String Function(num amount) money;
  final void Function(String id, bool ticked) onToggle;
  final ValueChanged<bool> onTickAll;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = state;
    final loans = s.loans;
    final title = l10n.repLoansCount(s.ticked.length);
    final showRows = s.hasChoice && s.error == null && loans != null;
    final hasLoans = showRows && loans.isNotEmpty;
    final locked = s.submitting;

    final Widget body;
    if (!s.hasChoice) {
      body = _EmptyCard(
        icon: Symbols.person_search_rounded,
        text: l10n.repChooseEmployeeAndPeriod,
      );
    } else if (s.error != null && !s.loading) {
      body = ReportErrorCard(error: s.error!, onRetry: onRetry);
    } else if (loans == null || (s.error != null && s.loading)) {
      body = ReportSkeleton(label: l10n.repLoadingLoansA11y, rows: 3);
    } else if (loans.isEmpty) {
      body = DimWhileLoading(
        loading: s.loading,
        child: _EmptyCard(
          icon: Symbols.task_alt_rounded,
          text: l10n.repNoOpenLoans,
        ),
      );
    } else {
      body = DimWhileLoading(
        loading: s.loading,
        child: IgnorePointer(
          ignoring: s.loading || locked,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              UmoCard(
                child: DividedRows(
                  children: [
                    for (final l in loans)
                      _LoanRow(
                        key: ValueKey(l.id),
                        loan: l,
                        ticked: !s.unticked.contains(l.id),
                        today: today,
                        money: money,
                        onChanged: (v) => onToggle(l.id, v),
                      ),
                  ],
                ),
              ),
              _TotalCard(label: l10n.repTotalToCharge, value: money(s.total)),
            ],
          ),
        ),
      );
    }

    final reduced = UmoMotion.reduced(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            // Select all drops under the title once both no longer fit.
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                children: [
                  Semantics(
                    header: true,
                    child: Text(title, style: RepType.sectionCount),
                  ),
                  if (hasLoans)
                    IgnorePointer(
                      ignoring: s.loading || locked,
                      child: SelectAllToggle(
                        value: s.allTicked,
                        onChanged: onTickAll,
                        label: l10n.repSelectAll,
                      ),
                    ),
                ],
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: reduced ? Duration.zero : UmoMotion.select,
            switchInCurve: UmoMotion.ease,
            switchOutCurve: UmoMotion.easeIn,
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              children: [...previous, ?current],
            ),
            child: KeyedSubtree(key: ValueKey(_stage(s)), child: body),
          ),
        ],
      ),
    );
  }

  /// Which card is up: rows cross-fade only when the kind of card changes.
  static int _stage(ChargeFormState s) {
    if (!s.hasChoice) return 0;
    if (s.error != null && !s.loading) return 1;
    final loans = s.loans;
    if (loans == null || s.error != null) return 2;
    return loans.isEmpty ? 3 : 4;
  }
}

class _LoanRow extends StatelessWidget {
  const _LoanRow({
    super.key,
    required this.loan,
    required this.ticked,
    required this.today,
    required this.money,
    required this.onChanged,
  });

  final ChargeLoan loan;
  final bool ticked;
  final DateTime today;
  final String Function(num amount) money;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final f = UmoDateFormat(l10n, currentYear: today.year);
    final sale = loan.loan.saleLabel;
    final date = loan.loan.voucherDate;
    final phone = loan.clientPhone;
    final balance = money(loan.loan.outstandingAmount);
    final paid = l10n.repPaidAmount(money(loan.loan.paidAmount));
    return CheckRow(
      checked: ticked,
      onChanged: onChanged,
      title: loan.clientName,
      amount: balance,
      meta: [sale, if (date != null) f.day(date)].join(' · '),
      detail: [if (phone != null) displayContactPhone(phone), paid].join(' · '),
      semanticLabel: l10n.repLoanRowA11y(loan.clientName, sale, balance),
    );
  }
}

/// "Total to charge" (padding 14 16): 17/22 600 label, 20/25 600 amount
/// that cross-fades as loans are ticked. The amount drops under the label
/// when they no longer fit on one line.
class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final large = umoLargeText(context);
    final amount = ChangingText(
      value,
      style: RepType.totalFigure,
      softWrap: false,
    );
    return MergeSemantics(
      child: UmoCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: large
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(label, style: UmoType.bodySemibold),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: amount,
                  ),
                ],
              )
            : Row(
                spacing: 12,
                children: [
                  Expanded(child: Text(label, style: UmoType.bodySemibold)),
                  amount,
                ],
              ),
      ),
    );
  }
}

/// The form's empty card (padding 28 24, centred, gap 8): a 40 pt #A1A1AA
/// glyph over 17/22 600 text, announced when it appears.
class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return UmoCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            ExcludeSemantics(
              child: Icon(icon, size: 40, color: UmoColors.chevron),
            ),
            Semantics(
              liveRegion: true,
              child: WholeWordsText(
                text,
                textAlign: TextAlign.center,
                style: UmoType.bodySemibold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
