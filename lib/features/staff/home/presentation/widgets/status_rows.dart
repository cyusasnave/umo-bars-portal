import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/features/staff/home/application/staff_home_controller.dart';
import 'package:umo_bars_portal/features/staff/home/presentation/sheets/attention_sheet.dart';
import 'package:umo_bars_portal/features/staff/home/presentation/widgets/home_rows.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_text.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/status_tones.dart';

/// Subscriptions: one row per lookup status, in lookup order, with its
/// count (0 included). A count that failed hides its row; nothing to show
/// shows Retry. Each row opens that status's list sheet (critic 37).
class StaffStatusSection extends StatelessWidget {
  const StaffStatusSection({
    super.key,
    required this.statuses,
    required this.onRetry,
  });

  /// Null: the lookup failed.
  final List<StaffStatusCount>? statuses;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = [
      for (final s in statuses ?? const <StaffStatusCount>[])
        if (s.count != null)
          _StatusRow(
            label: enumLabel(s.status.name),
            tone: staffStatusTone(s.status.name),
            count: s.count!,
            onTap: () => showStaffAttentionSheet(
              context,
              kind: StaffAttentionKind.status,
              status: s.status,
              count: s.count,
            ),
          ),
    ];
    return StaffHomeSection(
      title: l10n.staffHomeSubscriptions,
      child: rows.isEmpty
          ? StaffSectionRetry(onRetry: onRetry)
          : StaffRowsCard(children: rows),
    );
  }
}

/// `.row` 54 pt: the status chip, the count (17/22 600 tabular) at the
/// right and the chevron. Read as '{status} subscriptions, {n}'.
class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.tone,
    required this.count,
    required this.onTap,
  });

  final String label;
  final ChipTone tone;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 1,
      pressedColor: UmoColors.surfacePressed,
      semanticLabel: context.l10n.staffHomeStatusA11y(label, count),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
          child: Row(
            spacing: 12,
            children: [
              Flexible(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: StatusChip(label: label, tone: tone),
                ),
              ),
              Text(formatCount(count), style: UmoType.amount, softWrap: false),
              const UmoChevron(),
            ],
          ),
        ),
      ),
    );
  }
}
