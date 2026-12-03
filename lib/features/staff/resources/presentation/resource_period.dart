import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_picker_sheet.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_dates.dart';

final _period = staffPeriodProvider(StaffPeriods.resourcesDateAdded);

/// The "Date added" sheet (Canvas 8 ResPeriod): the shared range picker
/// with All time first, then Today, Yesterday, This week and This month; a
/// tile applies and closes, a custom range applies with Show. True when the
/// period changed.
Future<bool> pickResourcesPeriod(BuildContext context, WidgetRef ref) async {
  final current = ref.read(_period);
  final picked = await showDatePickerSheet(
    context,
    current: current,
    today: ref.read(staffTodayProvider),
    presets: staffListPresets,
    title: context.l10n.staffResourcesDateAdded,
  );
  if (picked == null || picked == current) return false;
  ref.read(_period.notifier).select(picked);
  return true;
}

/// Back to All time ("Clear search and date").
void resetResourcesPeriod(WidgetRef ref) => ref
    .read(_period.notifier)
    .select(Period.preset(PeriodPreset.allTime, ref.read(staffTodayProvider)));

/// The period button: "All time", "Today · Sun 29/11", "1/11 – 29/11",
/// read as "Date added, Today. Change".
class ResourcesPeriodButton extends ConsumerWidget {
  const ResourcesPeriodButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final period = ref.watch(_period);
    final today = ref.watch(staffTodayProvider);
    final f = UmoDateFormat(l10n, currentYear: today.year);
    return PeriodButton.label(
      label: period.label(f),
      semanticLabel: l10n.staffResourcesDateAddedA11y(
        period.name(f) ?? period.span(f),
      ),
      onTap: onTap,
      placement: PeriodButtonPlacement.leading,
    );
  }
}
