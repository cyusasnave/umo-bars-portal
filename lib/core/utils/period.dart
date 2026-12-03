import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';

/// A quick period. Always compared by identity, never by its translated
/// name. Ranges are anchored on the business date T, never the phone's date.
enum PeriodPreset {
  /// [T, T].
  today,

  /// [T−1, T−1].
  yesterday,

  /// [T−2, T−2], named by its long weekday ("Friday"): one-date tiles only.
  dayBefore,

  /// [T−6, T].
  last7Days,

  /// [T−29, T].
  last30Days,

  /// The portal's week: Sunday through Saturday around T (later lists).
  thisWeek,

  /// First to last day of T's month, as the portal sends it; the tile reads
  /// "November".
  thisMonth,

  /// First to last day of the month before T's.
  lastMonth,

  /// 1 Jan to 31 Dec of T's year, as the portal sends it.
  thisYear,

  /// 1 Jan to 31 Dec of the year before.
  lastYear,

  /// No dates at all; named "All time" (Canvases 6–8).
  allTime,

  /// No dates at all; named "All" (Canvases 4–5).
  all;

  /// Home's eight tiles, row by row.
  static const home = [
    today,
    yesterday,
    last7Days,
    last30Days,
    thisMonth,
    lastMonth,
    thisYear,
    lastYear,
  ];

  /// The later canvases' list filters (Canvas 0 range board).
  static const lists = [today, yesterday, thisWeek, thisMonth, allTime];

  /// One-date pickers: Today, Yesterday, the day before.
  static const oneDate = [today, yesterday, dayBefore];

  /// Canvas 4's Purchases, Pending and Supplier returns: All last, named
  /// "All" with "Any day" as its span.
  static const purchases = [today, yesterday, thisWeek, thisMonth, all];

  /// The four movement lists (Canvas 4): no All.
  static const movements = [today, yesterday, thisWeek, thisMonth];

  /// Canvas 6's range screens: All time first (critic 33).
  static const reports = [allTime, today, yesterday, thisWeek, thisMonth];

  /// The balance sheet's "As of" tiles (one-date mode).
  static const asOf = [today, yesterday];

  bool get isOpenEnded => this == allTime || this == all;

  /// The inclusive dates for business date [today]; null for open-ended
  /// presets.
  ({DateTime from, DateTime to})? rangeFor(DateTime today) {
    final t = dateOnly(today);
    return switch (this) {
      PeriodPreset.today => (from: t, to: t),
      PeriodPreset.yesterday => _day(addDays(t, -1)),
      PeriodPreset.dayBefore => _day(addDays(t, -2)),
      PeriodPreset.last7Days => (from: addDays(t, -6), to: t),
      PeriodPreset.last30Days => (from: addDays(t, -29), to: t),
      PeriodPreset.thisWeek => _week(t),
      PeriodPreset.thisMonth => _month(t.year, t.month),
      PeriodPreset.lastMonth => _month(t.year, t.month - 1),
      PeriodPreset.thisYear => _year(t.year),
      PeriodPreset.lastYear => _year(t.year - 1),
      PeriodPreset.allTime || PeriodPreset.all => null,
    };
  }

  static ({DateTime from, DateTime to}) _day(DateTime d) => (from: d, to: d);

  static ({DateTime from, DateTime to}) _week(DateTime t) {
    final sunday = addDays(t, -(t.weekday % 7));
    return (from: sunday, to: addDays(sunday, 6));
  }

  // DateTime normalises month 0 to December of the year before.
  static ({DateTime from, DateTime to}) _month(int year, int month) =>
      (from: DateTime(year, month), to: DateTime(year, month + 1, 0));

  static ({DateTime from, DateTime to}) _year(int year) =>
      (from: DateTime(year), to: DateTime(year, 12, 31));
}

/// A chosen period: a [preset] with the dates it had for the business date
/// it was made for, a custom range, or one day picked on a one-date wheel.
/// Open-ended presets carry no dates.
///
/// Presets follow the business date: call [rebase] with the new T after a
/// rollover; custom ranges and days stay as picked.
@immutable
class Period {
  const Period._(this.preset, this.from, this.to, {this.isDay = false});

  /// [preset]'s dates for business date [today].
  factory Period.preset(PeriodPreset preset, DateTime today) {
    final range = preset.rangeFor(today);
    return Period._(preset, range?.from, range?.to);
  }

  /// Home's default.
  factory Period.today(DateTime today) =>
      Period.preset(PeriodPreset.today, today);

  /// A range from the wheels, inclusive; the ends are put in order.
  factory Period.custom(DateTime from, DateTime to) {
    final a = dateOnly(from);
    final b = dateOnly(to);
    return compareDays(a, b) <= 0 ? Period._(null, a, b) : Period._(null, b, a);
  }

  /// One day from a one-date wheel ("Thu 19/11").
  factory Period.day(DateTime date) {
    final d = dateOnly(date);
    return Period._(null, d, d, isDay: true);
  }

  /// Null for a custom range or a picked day.
  final PeriodPreset? preset;

  /// Both null only for open-ended presets.
  final DateTime? from;
  final DateTime? to;

  /// Picked on a one-date wheel: labelled with its weekday.
  final bool isDay;

  bool get isCustom => preset == null;

  bool get isOpenEnded => from == null || to == null;

  /// Inclusive count of days; null when open-ended.
  int? get dayCount => isOpenEnded ? null : inclusiveDays(from!, to!);

  /// The same preset recomputed for business date [today]; custom periods
  /// are returned unchanged.
  Period rebase(DateTime today) {
    final p = preset;
    return p == null ? this : Period.preset(p, today);
  }

  // ---- Query helpers: no screen formats dates itself. ----

  /// `startDate` / `endDate` (daily-report, reports); empty when open-ended.
  Map<String, String> get dateQuery => isOpenEnded
      ? const {}
      : {'startDate': isoDate(from!), 'endDate': isoDate(to!)};

  /// `businessDateFrom` / `businessDateTo` (sales, drafts). With
  /// [onlyToForToday], Today sends only `businessDateTo` so earlier nights
  /// still show (Orders' Open and Paid tabs).
  Map<String, String> businessDateQuery({bool onlyToForToday = false}) {
    if (isOpenEnded) return const {};
    if (onlyToForToday && preset == PeriodPreset.today) {
      return {'businessDateTo': isoDate(to!)};
    }
    return {'businessDateFrom': isoDate(from!), 'businessDateTo': isoDate(to!)};
  }

  /// [params] with this period's dates set (`startDate`/`endDate`, or the
  /// business-date pair with [businessDate]); any dates already there are
  /// replaced.
  ListParams applyTo(
    ListParams params, {
    bool businessDate = false,
    bool onlyToForToday = false,
  }) {
    final toOnly = onlyToForToday && preset == PeriodPreset.today;
    return ListParams(
      page: params.page,
      size: params.size,
      search: params.search,
      startDate: businessDate ? null : from,
      endDate: businessDate ? null : to,
      businessDateFrom: businessDate && !toOnly ? from : null,
      businessDateTo: businessDate ? to : null,
      filters: params.filters,
    );
  }

  // ---- Labels ----

  /// The preset's name ("Today", "Friday"); null for custom periods.
  String? name(UmoDateFormat f) => switch (preset) {
    null => null,
    PeriodPreset.today => f.l10n.periodToday,
    PeriodPreset.yesterday => f.l10n.periodYesterday,
    PeriodPreset.dayBefore => f.weekdayLong(from!),
    PeriodPreset.last7Days => f.l10n.periodLast7Days,
    PeriodPreset.last30Days => f.l10n.periodLast30Days,
    PeriodPreset.thisWeek => f.l10n.periodThisWeek,
    PeriodPreset.thisMonth => f.l10n.periodThisMonth,
    PeriodPreset.lastMonth => f.l10n.periodLastMonth,
    PeriodPreset.thisYear => f.l10n.periodThisYear,
    PeriodPreset.lastYear => f.l10n.periodLastYear,
    PeriodPreset.allTime => f.l10n.periodAllTime,
    PeriodPreset.all => f.l10n.periodAll,
  };

  /// The dates part: "Sat 28/11", "22/11 – 28/11", "November", "2026",
  /// "Any day"; a custom range "3/11 – 9/11" (one day "28/11"); a picked day
  /// "Thu 19/11".
  String span(UmoDateFormat f) {
    if (isOpenEnded) return f.l10n.periodAnyDay;
    final a = from!;
    final b = to!;
    if (isDay) return f.day(a);
    return switch (preset) {
      null => f.range(a, b),
      PeriodPreset.today ||
      PeriodPreset.yesterday ||
      PeriodPreset.dayBefore => f.day(a),
      PeriodPreset.thisMonth || PeriodPreset.lastMonth => f.monthLong(a.month),
      PeriodPreset.thisYear || PeriodPreset.lastYear => '${a.year}',
      _ => f.range(a, b),
    };
  }

  /// The trigger text: "Today · Sat 28/11", "All time" alone, and only the
  /// span for a custom range ("3/11 – 9/11") or a picked day ("Thu 19/11").
  String label(UmoDateFormat f) {
    final n = name(f);
    if (n == null) return span(f);
    if (isOpenEnded) return n;
    return f.l10n.periodLabel(n, span(f));
  }

  /// "Period: Today, Sat 28/11. Change period" / "Period: 3/11 – 9/11.
  /// Change period".
  String semanticLabel(UmoDateFormat f) {
    final n = name(f);
    if (n == null) return f.l10n.periodButtonCustomA11y(span(f));
    if (isOpenEnded) return f.l10n.periodButtonCustomA11y(n);
    return f.l10n.periodButtonA11y(n, span(f));
  }

  @override
  bool operator ==(Object other) =>
      other is Period &&
      other.preset == preset &&
      other.isDay == isDay &&
      _sameDay(other.from, from) &&
      _sameDay(other.to, to);

  static bool _sameDay(DateTime? a, DateTime? b) =>
      a == null || b == null ? a == b : isSameDay(a, b);

  @override
  int get hashCode => Object.hash(
    preset,
    isDay,
    from == null ? null : isoDate(from!),
    to == null ? null : isoDate(to!),
  );

  @override
  String toString() =>
      'Period(${preset?.name ?? (isDay ? 'day' : 'custom')}, '
      '${from == null ? '-' : isoDate(from!)}…${to == null ? '-' : isoDate(to!)})';
}

/// A year filter's choice: [year], or any year when null.
@immutable
class YearPick {
  const YearPick(this.year);

  const YearPick.any() : year = null;

  final int? year;

  bool get isAny => year == null;

  /// The trigger: "Year · 2026" or "Any year".
  String label(AppLocalizations l10n) => year == null
      ? l10n.periodAnyYear
      : l10n.periodLabel(l10n.periodYear, '$year');

  @override
  bool operator ==(Object other) => other is YearPick && other.year == year;

  @override
  int get hashCode => year.hashCode;
}
