import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/features/staff/home/presentation/widgets/attention_rows.dart';
import 'package:umo_bars_portal/features/staff/shared/presentation/staff_type.dart';

/// Nothing needs attention: padding 18 16, gap 12, the green task_alt tile,
/// "All caught up" 17/22 600 over the 14/19 body. Not tappable.
class StaffCaughtUpCard extends StatelessWidget {
  const StaffCaughtUpCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MergeSemantics(
      child: UmoCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Row(
          spacing: 12,
          children: [
            const StaffTintTile(
              icon: Symbols.task_alt_rounded,
              tint: StaffTints.success,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    l10n.staffHomeCaughtUpTitle,
                    style: UmoType.bodySemibold,
                  ),
                  Text(l10n.staffHomeCaughtUpBody, style: UmoType.hint),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
