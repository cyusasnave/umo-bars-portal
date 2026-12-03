import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';

/// Canvas 6 colours the core tokens don't carry (rep.css); tokens.dart stays
/// untouched (critic 57).
abstract final class RepColors {
  /// "Out" / "Credit" chip fill and text.
  static const outSubtle = Color(0xFFFFF7ED);
  static const onOut = Color(0xFF9A3412);

  /// The skipped-loans panel's ring and reason text (#FFFBEB fill =
  /// [UmoColors.warningSubtle], title [UmoColors.warning]).
  static const warningRing = Color(0xFFFDE68A);
  static const warningText = Color(0xFF78350F);

  /// Statement lines, sub-head totals and loan panel text (= tileIcon).
  static const textMuted = UmoColors.tileIcon;

  /// A negative amount (".neg"; test with `isNegativeApiAmount`).
  static const negative = UmoColors.danger;

  /// Trial balance total row's key text (#DBEAFE).
  static const onPrimaryMuted = UmoColors.spinnerTrack;

  /// The revert summary panel and loan panels (#F4F4F5).
  static const panel = UmoColors.tile;
}

/// The highlighted result row (".hlrow") shadow.
abstract final class RepShadow {
  static const highlight = [
    BoxShadow(color: Color(0x0F101828), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x1A101828), offset: Offset(0, 6), blurRadius: 16),
  ];
}

const _tabular = [FontFeature.tabularFigures()];

/// Canvas 6 text styles the core type scale doesn't carry.
abstract final class RepType {
  /// The count under a list ("5 movements"): 13/18 #71717A tabular.
  static final listCount = UmoType.footnote.copyWith(
    color: UmoColors.textTertiary,
  );

  /// A summary figure's value (".sum .fig .v"): 20/26 600 tabular.
  static final figureValueStrong = UmoType.figureValue.copyWith(
    fontWeight: FontWeight.w600,
  );

  /// The charge form's "Total to charge" amount: 20/25 600 tabular.
  static final totalFigure = UmoType.cardTitle.copyWith(fontFeatures: _tabular);

  /// The charge form's "Loans (3)" header: 17/22 600 tabular.
  static final sectionCount = UmoType.bodySemibold.copyWith(
    fontFeatures: _tabular,
  );

  /// A statement category's total: 17/22 700 tabular.
  static final statementTotal = UmoType.bodySemibold.copyWith(
    fontWeight: FontWeight.w700,
    fontFeatures: _tabular,
  );

  /// An accordion group's name (".acc"): 17/22 500.
  static final groupName = UmoType.bodyStrong;

  /// An accordion group's total: 17/22 600 tabular.
  static final groupTotal = UmoType.amount;

  /// A sub-head (".subh"): 13/18 600 #52525B, capitals with 0.04 em
  /// tracking (upper-case the text when drawing it).
  static final statementSubhead = UmoType.footnote.copyWith(
    fontWeight: FontWeight.w600,
    letterSpacing: 13 * 0.04,
    fontFeatures: const [],
  );

  /// A sub-head's total: 13/18 600 #3F3F46 tabular.
  static final statementSubheadTotal = UmoType.footnote.copyWith(
    fontWeight: FontWeight.w600,
    color: RepColors.textMuted,
  );

  /// A ledger line (".lrow"): 15/20 #3F3F46.
  static final statementLine = UmoType.meta.copyWith(
    color: RepColors.textMuted,
  );

  /// A ledger line's amount: 15/20 #3F3F46 tabular.
  static final statementLineAmount = statementLine.copyWith(
    fontFeatures: _tabular,
  );

  /// The highlighted result row: 17/22 600 white.
  static final highlight = UmoType.bodySemibold.copyWith(
    color: UmoColors.onPrimary,
  );

  /// The highlighted row's value: 17/22 600 white tabular.
  static final highlightValue = highlight.copyWith(fontFeatures: _tabular);

  /// Trial balance "Debit" / "Credit": 13/20 #71717A.
  static final tbKey = UmoType.footnote.copyWith(
    height: 20 / 13,
    color: UmoColors.textTertiary,
    fontFeatures: const [],
  );

  /// Trial balance amounts: 15/20 tabular.
  static final tbAmount = UmoType.meta.copyWith(
    color: UmoColors.text,
    fontFeatures: _tabular,
  );

  /// Trial balance total row: 17/22 700 white tabular.
  static final tbTotal = UmoType.bodySemibold.copyWith(
    fontWeight: FontWeight.w700,
    color: UmoColors.onPrimary,
    fontFeatures: _tabular,
  );

  /// Loan panel text (".lchip"): 14/19 #3F3F46 tabular.
  static final loanChip = UmoType.hint.copyWith(
    color: RepColors.textMuted,
    fontFeatures: _tabular,
  );

  /// A loan panel's amount: 14/19 600 #09090B tabular.
  static final loanChipAmount = loanChip.copyWith(
    fontWeight: FontWeight.w600,
    color: UmoColors.text,
  );

  /// A row's third line: 14/19 #71717A tabular.
  static final detail = UmoType.hint.copyWith(
    color: UmoColors.textTertiary,
    fontFeatures: _tabular,
  );

  /// A ledger transaction's "Balance RWF 420,000": 14/19 #52525B tabular.
  static final detailTrailing = UmoType.hint.copyWith(fontFeatures: _tabular);

  /// The revert summary's client: 17/22 600.
  static final summaryTitle = UmoType.bodySemibold;

  /// The skipped panel's title: 15/20 600 #92400E tabular.
  static final skippedTitle = UmoType.compactButton.copyWith(
    color: UmoColors.warning,
    fontFeatures: _tabular,
  );

  /// A skipped loan's line: 15/20 500 #09090B tabular.
  static final skippedLine = UmoType.notice.copyWith(
    fontWeight: FontWeight.w500,
    fontFeatures: _tabular,
  );

  /// A skipped loan's reason: 14/19 #78350F.
  static final skippedReason = UmoType.hint.copyWith(
    color: RepColors.warningText,
  );
}

/// The direction chips (".chip"): 22 pt, radius 11, padding 0 8, 12/22 600.
/// [RepChip.inflow] "In" / "Debit" #ECFDF3 / #166534; [RepChip.outflow]
/// "Out" / "Credit" #FFF7ED / #9A3412.
class RepChip extends StatelessWidget {
  const RepChip.inflow(this.label, {super.key})
    : _fill = UmoColors.successSubtle,
      _text = UmoColors.success;

  const RepChip.outflow(this.label, {super.key})
    : _fill = RepColors.outSubtle,
      _text = RepColors.onOut;

  final String label;
  final Color _fill;
  final Color _text;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 22),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _fill,
        borderRadius: BorderRadius.circular(UmoRadius.chip),
      ),
      child: Text(
        label,
        softWrap: umoLargeText(context),
        style: UmoType.chip.copyWith(color: _text),
      ),
    );
  }
}
