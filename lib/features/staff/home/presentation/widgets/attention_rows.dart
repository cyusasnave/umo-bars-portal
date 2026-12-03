import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/features/staff/home/application/staff_home_controller.dart';
import 'package:umo_bars_portal/features/staff/home/presentation/sheets/attention_sheet.dart';
import 'package:umo_bars_portal/features/staff/home/presentation/widgets/caught_up_card.dart';
import 'package:umo_bars_portal/features/staff/home/presentation/widgets/home_rows.dart';
import 'package:umo_bars_portal/features/staff/shared/presentation/staff_type.dart';

typedef _Tint = ({Color bg, Color fg});

/// Needs attention: Overdue invoices, Failed payments and Suspended
/// customers (owner decision 2 leaves out Renewals and Trials), each only
/// with a count above 0, in that order. A count that failed hides its row;
/// all three at 0 show All caught up; nothing to show and a count failed
/// shows Retry.
class StaffAttentionSection extends StatelessWidget {
  const StaffAttentionSection({
    super.key,
    required this.data,
    required this.onRetry,
  });

  final StaffHomeData data;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = [
      for (final (kind, key, label, icon, tint) in [
        (
          StaffAttentionKind.overdue,
          StaffHomeCount.overdue,
          l10n.staffHomeOverdueInvoices,
          Symbols.receipt_long_rounded,
          StaffTints.danger,
        ),
        (
          StaffAttentionKind.failed,
          StaffHomeCount.failed,
          l10n.staffHomeFailedPayments,
          Symbols.credit_card_off_rounded,
          StaffTints.danger,
        ),
        (
          StaffAttentionKind.suspended,
          StaffHomeCount.suspended,
          l10n.staffHomeSuspendedCustomers,
          Symbols.pause_circle_rounded,
          StaffTints.caution,
        ),
      ])
        if ((data[key] ?? 0) > 0)
          _AttentionRow(
            icon: icon,
            label: label,
            count: data[key]!,
            tint: tint,
            onTap: () =>
                showStaffAttentionSheet(context, kind: kind, count: data[key]),
          ),
    ];

    final Widget child;
    if (rows.isNotEmpty) {
      child = StaffRowsCard(children: rows);
    } else if (data.caughtUp) {
      child = const StaffCaughtUpCard();
    } else {
      child = StaffSectionRetry(onRetry: onRetry);
    }
    return StaffHomeSection(title: l10n.staffHomeNeedsAttention, child: child);
  }
}

/// `.row` 60 pt (padding 10 10 10 16, gap 12): the 36 pt tinted tile (r11,
/// 21 pt glyph), the label, the tinted count pill (28 pt, r14, 15/700
/// tabular) and the chevron. Read as '{label}, {count}'.
class _AttentionRow extends StatelessWidget {
  const _AttentionRow({
    required this.icon,
    required this.label,
    required this.count,
    required this.tint,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int count;
  final _Tint tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      semanticLabel: context.l10n.staffHomeAttentionA11y(label, count),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
          child: Row(
            spacing: 12,
            children: [
              StaffTintTile(icon: icon, tint: tint),
              Expanded(child: Text(label, style: UmoType.body)),
              Container(
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                padding: const EdgeInsets.symmetric(horizontal: 9),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tint.bg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  formatCount(count),
                  softWrap: false,
                  style: UmoType.body.copyWith(
                    fontSize: 15,
                    height: 20 / 15,
                    fontWeight: FontWeight.w700,
                    color: tint.fg,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const UmoChevron(),
            ],
          ),
        ),
      ),
    );
  }
}

/// `.atile`: 36 pt, 11 pt corners, a 21 pt glyph in the tint. Decorative.
class StaffTintTile extends StatelessWidget {
  const StaffTintTile({super.key, required this.icon, required this.tint});

  final IconData icon;
  final ({Color bg, Color fg}) tint;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: tint.bg,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, size: 21, color: tint.fg),
      ),
    );
  }
}
