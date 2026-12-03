import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/session_period.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_picker_sheet.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';

/// Opens a report's period sheet and keeps the pick in [scope] (a
/// [ReportPeriods] scope) for the session. Range screens: the Canvas 6
/// tiles (All time, Today, Yesterday, This week, This month) and the custom
/// range, titled [title] ("Period"; Charged loans "Date charged"). With
/// [asOf] (the balance sheet): one-date mode titled "As of", tiles Today
/// and Yesterday, "Show as of Thu 19/11".
///
/// Returns the new period, or null when nothing changed (closed, the
/// applied tile again, or the business switched meanwhile). With an
/// [asOfYear] applied the screen shows 31 Dec of it, so no tile is marked
/// and any pick, Today included, counts as a change (it clears the year).
Future<Period?> pickReportPeriod(
  BuildContext context,
  WidgetRef ref, {
  required PeriodScope scope,
  bool asOf = false,
  int? asOfYear,
  String? title,
}) async {
  final today = ref.read(businessDateProvider);
  if (today == null) return null;
  final l10n = context.l10n;
  final businessId = ref.read(activeBusinessIdProvider);
  final provider = screenPeriodProvider(scope);
  final current = ref.read(provider);
  final shown = asOf && asOfYear != null ? null : current;
  final picked = await showWhileSameBusiness(
    context,
    () => asOf
        ? showDatePickerSheet(
            context,
            current: shown,
            today: today,
            mode: UmoDatePickerMode.single,
            presets: PeriodPreset.asOf,
            title: title ?? l10n.repAsOfSheet,
            singleCta: l10n.repAsOfCta,
          )
        : showDatePickerSheet(
            context,
            current: current,
            today: today,
            presets: PeriodPreset.reports,
            title: title,
          ),
  );
  if (picked == null || (shown != null && picked == current)) return null;
  if (ref.read(activeBusinessIdProvider) != businessId) return null;
  if (picked != current) ref.read(provider.notifier).select(picked);
  return picked;
}

/// The balance sheet's trigger text: "As of today · Sun 29/11", "As of
/// yesterday · Sat 28/11", "As of Thu 19/11"; with a [year] filter (which
/// resets the date to today) "As of 31/12/2025".
String asOfLabel(Period period, UmoDateFormat f, {int? year}) {
  final l10n = f.l10n;
  if (year != null) return l10n.repAsOfDay(f.short(DateTime(year, 12, 31)));
  final day = f.day(period.to ?? period.from ?? DateTime.now());
  return switch (period.preset) {
    PeriodPreset.today => l10n.repAsOfToday(day),
    PeriodPreset.yesterday => l10n.repAsOfYesterday(day),
    _ => l10n.repAsOfDay(day),
  };
}

/// "As of Today. Change" / "As of Yesterday. Change" / "As of Thu 19/11.
/// Change" (with a year: "As of 31/12/2025. Change").
String asOfSemanticLabel(Period period, UmoDateFormat f, {int? year}) {
  final l10n = f.l10n;
  if (year != null) return l10n.repAsOfA11y(f.short(DateTime(year, 12, 31)));
  final name = period.name(f) ?? f.day(period.to ?? DateTime.now());
  return l10n.repAsOfA11y(name);
}

/// The balance sheet's export subtitle period: "As of Sun 29/11" (any
/// preset), "As of 31/12/2025" with a year.
String asOfExportLabel(Period period, UmoDateFormat f, {int? year}) {
  final l10n = f.l10n;
  if (year != null) return l10n.repAsOfDay(f.short(DateTime(year, 12, 31)));
  return l10n.repAsOfDay(f.day(period.to ?? DateTime.now()));
}

/// What the balance sheet sends (critic 15): As of today nothing (all to
/// date); yesterday or a picked day `endDate` only (the server ignores
/// `startDate`); a [year] alone `year` (31 Dec of it; the server ignores the
/// year whenever a date is sent, so a year always goes without one).
Map<String, String> asOfQuery(Period period, {int? year}) {
  if (year != null) return {'year': '$year'};
  final to = period.to;
  if (period.preset == PeriodPreset.today || to == null) return const {};
  return {'endDate': isoDate(to)};
}

/// The one period button of a report screen (".periodbtn", leading), over
/// [scope]: "All time", "Today · Sun 29/11", "3/11 – 9/11"; with [asOf] the
/// balance sheet's "As of today · Sun 29/11" (see [asOfLabel]; [asOfYear]
/// is the applied year filter). A skeleton until the business date is
/// known. Tapping opens [pickReportPeriod]; [onChanged] runs after a new
/// period is kept (scroll to top; the balance sheet clears its year).
/// [semanticLabelOf] rewords the label for screen readers (Charged loans:
/// "Date charged, {period}. Change").
class ReportPeriodButton extends ConsumerWidget {
  const ReportPeriodButton({
    super.key,
    required this.scope,
    this.asOf = false,
    this.asOfYear,
    this.title,
    this.semanticLabelOf,
    this.onChanged,
  });

  final PeriodScope scope;
  final bool asOf;
  final int? asOfYear;
  final String? title;
  final String Function(String label)? semanticLabelOf;
  final ValueChanged<Period>? onChanged;

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final picked = await pickReportPeriod(
      context,
      ref,
      scope: scope,
      asOf: asOf,
      asOfYear: asOfYear,
      title: title,
    );
    if (picked != null) onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(screenPeriodProvider(scope));
    final today = ref.watch(businessDateProvider);
    void tap() => unawaited(_pick(context, ref));
    if (period == null || today == null) {
      return PeriodButton(
        period: null,
        placement: PeriodButtonPlacement.leading,
        onTap: tap,
      );
    }
    final f = UmoDateFormat(context.l10n, currentYear: today.year);
    final label = asOf ? asOfLabel(period, f, year: asOfYear) : period.label(f);
    final semantic =
        semanticLabelOf?.call(label) ??
        (asOf
            ? asOfSemanticLabel(period, f, year: asOfYear)
            : period.semanticLabel(f));
    return PeriodButton.label(
      label: label,
      semanticLabel: semantic,
      placement: PeriodButtonPlacement.leading,
      onTap: tap,
    );
  }
}
