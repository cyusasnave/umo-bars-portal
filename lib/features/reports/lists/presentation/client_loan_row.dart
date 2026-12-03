import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/phone.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/features/reports/shared/data/client_loans_data.dart';
import 'package:umo_bars_portal/features/reports/shared/presentation/rep_styles.dart';

/// Loans shown before "+N more".
const kClientLoansShown = 2;

/// One client of Client loans (not tappable as a whole; padding 12 16 10
/// 16, gap 8):
///
/// - the head, one node "Aline Uwase, total RWF 28,000, 0788 412 330": the
///   name (wraps, never cut) and the client's total loan, then the phone;
/// - the loans box (#F4F4F5, radius 12, padding 10 12, gap 10), a list
///   "3 loans of Aline Uwase": each loan its amount, `calendar_today` and
///   the sale's day, then `person` and the server (lines without data are
///   left out). Two show; "+1 more" opens the rest in place and becomes
///   "Show less" ([expanded], [onToggle]; 200 ms, at once under Reduce
///   Motion). The link is drawn 32 pt tall in a 48 pt target.
///
/// At the accessibility sizes the total drops under the name and each
/// loan's lines stack.
class ClientLoanRow extends StatelessWidget {
  const ClientLoanRow({
    super.key,
    required this.client,
    required this.dates,
    required this.currency,
    required this.expanded,
    required this.onToggle,
  });

  final ClientLoans client;
  final UmoDateFormat dates;
  final String currency;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final large = umoLargeText(context);
    final total = formatMoney(client.outstanding, currency: currency);
    final phone = client.clientPhone == null
        ? null
        : displayPhone(client.clientPhone!);

    final name = Text(client.clientName, style: UmoType.bodyStrong);
    final amount = Text(total, style: UmoType.amount, softWrap: false);
    final line1 = large
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              name,
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: amount,
              ),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: 12,
            children: [
              Expanded(child: name),
              amount,
            ],
          );
    final head = Semantics(
      container: true,
      label: [
        l10n.repClientTotalA11y(
          client.clientName,
          spokenSignedText(l10n, total),
        ),
        ?phone,
      ].join(', '),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 3,
        children: [
          line1,
          if (phone != null) Text(phone, style: UmoType.metaTabular),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          head,
          _LoansBox(
            client: client,
            dates: dates,
            currency: currency,
            expanded: expanded,
            onToggle: onToggle,
          ),
        ],
      ),
    );
  }
}

class _LoansBox extends StatelessWidget {
  const _LoansBox({
    required this.client,
    required this.dates,
    required this.currency,
    required this.expanded,
    required this.onToggle,
  });

  final ClientLoans client;
  final UmoDateFormat dates;
  final String currency;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final loans = client.loans;
    final hasMore = loans.length > kClientLoansShown;
    final shown = expanded || !hasMore
        ? loans
        : loans.take(kClientLoansShown).toList(growable: false);
    final hidden = loans.length - kClientLoansShown;
    final duration = UmoMotion.reduced(context)
        ? Duration.zero
        : UmoMotion.expand;

    return Container(
      // The link's 48 pt target takes 8 pt of the 10 pt gap and padding
      // above and below its 32 pt drawing.
      padding: EdgeInsets.fromLTRB(12, 10, 12, hasMore ? 2 : 10),
      decoration: BoxDecoration(
        color: RepColors.panel,
        borderRadius: BorderRadius.circular(12),
      ),
      child: AnimatedSize(
        duration: duration,
        curve: UmoMotion.ease,
        alignment: AlignmentDirectional.topStart,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              container: true,
              explicitChildNodes: true,
              role: SemanticsRole.list,
              label: l10n.repLoansOfA11y(loans.length, client.clientName),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  for (var i = 0; i < shown.length; i++)
                    _fadeInLater(
                      context,
                      i >= kClientLoansShown,
                      _LoanLines(
                        key: ValueKey(shown[i].id),
                        loan: shown[i],
                        dates: dates,
                        currency: currency,
                      ),
                    ),
                ],
              ),
            ),
            if (hasMore)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: _MoreLink(
                  key: const ValueKey('more'),
                  label: expanded
                      ? l10n.repShowLess
                      : l10n.repMoreLoans(hidden),
                  semanticLabel: expanded
                      ? l10n.repShowLess
                      : l10n.repMoreLoansA11y(hidden),
                  expanded: expanded,
                  onTap: onToggle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// The loans opened by "+N more" fade in over 200 ms (at once under
  /// Reduce Motion).
  Widget _fadeInLater(BuildContext context, bool later, Widget child) {
    if (!later || UmoMotion.reduced(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: UmoMotion.expand,
      curve: UmoMotion.ease,
      builder: (context, t, child) => Opacity(opacity: t, child: child),
      child: child,
    );
  }
}

/// One loan (".lchip", 14/19 #3F3F46 tabular, lines 3 pt apart): the amount
/// (600 #09090B) and, 12 pt after it, `calendar_today` 16 and the day; then
/// `person` 16 and the server's name, wrapping. One list item read "RWF
/// 9,500, Sun 29/11, Jean Niyonzima".
class _LoanLines extends StatelessWidget {
  const _LoanLines({
    super.key,
    required this.loan,
    required this.dates,
    required this.currency,
  });

  final ClientLoan loan;
  final UmoDateFormat dates;
  final String currency;

  static Widget _glyph(IconData icon) => SizedBox(
    height: 19,
    child: Icon(icon, size: 16, color: UmoColors.textTertiary),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final large = umoLargeText(context);
    final amount = formatMoney(loan.outstandingAmount, currency: currency);
    final voucherDate = loan.voucherDate;
    final day = voucherDate == null ? null : dates.day(voucherDate);
    final server = loan.serverName;

    final amountText = Text(amount, style: RepType.loanChipAmount);
    final dayRow = day == null
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              _glyph(Symbols.calendar_today_rounded),
              Flexible(child: Text(day, style: RepType.loanChip)),
            ],
          );
    final Widget lineA = dayRow == null
        ? amountText
        : large
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 3,
            children: [amountText, dayRow],
          )
        : Row(
            spacing: 12,
            children: [
              amountText,
              Flexible(child: dayRow),
            ],
          );

    return Semantics(
      container: true,
      role: SemanticsRole.listItem,
      label: [spokenSignedText(l10n, amount), ?day, ?server].join(', '),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 3,
        children: [
          lineA,
          if (server != null)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                _glyph(Symbols.person_rounded),
                Expanded(child: Text(server, style: RepType.loanChip)),
              ],
            ),
        ],
      ),
    );
  }
}

/// "+1 more" / "Show less" (".tlink" height 32, padding 0, start-aligned,
/// 15/20 600 #2563EB) in a 48 pt target; reports its expanded state and
/// keeps focus across the toggle.
class _MoreLink extends StatelessWidget {
  const _MoreLink({
    super.key,
    required this.label,
    required this.semanticLabel,
    required this.expanded,
    required this.onTap,
  });

  final String label;
  final String semanticLabel;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Pressable(
        onTap: onTap,
        haptic: UmoHaptic.selection,
        expanded: expanded,
        semanticLabel: semanticLabel,
        excludeSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            child: Text(
              label,
              style: UmoType.link.copyWith(
                color: UmoColors.primary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
