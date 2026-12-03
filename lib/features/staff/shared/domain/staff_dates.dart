import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/utils/session_period.dart';

/// 'yyyy-MM-dd HH:mm:00' from the picked wall clock (device-manager's
/// version dates; minute precision, never converted to UTC).
String formatApiDateTime(DateTime d) =>
    '${isoDate(d)} '
    '${d.hour.toString().padLeft(2, '0')}:'
    '${d.minute.toString().padLeft(2, '0')}:00';

/// 'Tue 1/12 · 08:00' (the year only outside the device's year).
String staffDateTime(UmoDateFormat f, DateTime d) =>
    f.l10n.staffDateTimeValue(f.day(d), f.time(d));

/// Date formats for staff screens: the year is the device's (staff have no
/// business day).
UmoDateFormat staffDateFormat(BuildContext context) =>
    UmoDateFormat(context.l10n, currentYear: DateTime.now().year);

/// Customers' and Resources' period tiles: All time first (Canvas 8).
const staffListPresets = [
  PeriodPreset.allTime,
  PeriodPreset.today,
  PeriodPreset.yesterday,
  PeriodPreset.thisWeek,
  PeriodPreset.thisMonth,
];

/// T for every staff period: the device date, rebuilt at local midnight.
final staffTodayProvider = Provider<DateTime>((ref) {
  final now = DateTime.now();
  final timer = Timer(
    addDays(dateOnly(now), 1).difference(now) + const Duration(seconds: 1),
    ref.invalidateSelf,
  );
  ref.onDispose(timer.cancel);
  return dateOnly(now);
});

/// The staff screens' periods.
abstract final class StaffPeriods {
  /// Resources' Date added (All time by default).
  static const resourcesDateAdded = PeriodScope(
    'staff.resources.dateAdded',
    defaultPreset: PeriodPreset.allTime,
  );
}

/// A staff screen's period, kept per user for the session (Lock keeps it,
/// another user forgets it). Presets follow the device date; custom ranges
/// stay as picked. Never null: staff need no business day.
///
/// ```dart
/// final period = ref.watch(staffPeriodProvider(StaffPeriods.resourcesDateAdded));
/// ref.read(staffPeriodProvider(scope).notifier).select(picked);
/// ```
final staffPeriodProvider =
    NotifierProvider.family<StaffPeriodNotifier, Period, PeriodScope>(
      StaffPeriodNotifier.new,
    );

class StaffPeriodNotifier extends Notifier<Period> {
  StaffPeriodNotifier(this.scope);

  final PeriodScope scope;
  Period? _picked;
  String? _userId;

  @override
  Period build() {
    final userId = ref.watch(
      sessionControllerProvider.select((s) => s.user?.id),
    );
    if (userId != _userId) {
      _picked = null;
      _userId = userId;
    }
    final today = ref.watch(staffTodayProvider);
    final period =
        _picked?.rebase(today) ?? Period.preset(scope.defaultPreset, today);
    _picked = period;
    return period;
  }

  void select(Period period) {
    _picked = period;
    state = period;
  }
}
