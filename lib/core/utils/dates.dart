import 'package:flutter/widgets.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';

/// The first day the wheels offer (years start at 2024).
final DateTime kFirstPickerDate = DateTime(2024);

/// Midnight of [d]'s calendar day, in local time.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// [days] calendar days after [d] (negative goes back). Safe across DST.
DateTime addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Negative when [a] is an earlier day than [b], 0 on the same day.
int compareDays(DateTime a, DateTime b) =>
    (a.year * 10000 + a.month * 100 + a.day) -
    (b.year * 10000 + b.month * 100 + b.day);

DateTime earlierDay(DateTime a, DateTime b) => compareDays(a, b) <= 0 ? a : b;

DateTime laterDay(DateTime a, DateTime b) => compareDays(a, b) >= 0 ? a : b;

/// [d] moved into [min] … [max] (either may be null).
DateTime clampDay(DateTime d, {DateTime? min, DateTime? max}) {
  if (max != null && compareDays(d, max) > 0) return dateOnly(max);
  if (min != null && compareDays(d, min) < 0) return dateOnly(min);
  return dateOnly(d);
}

/// Days from [from] to [to] counting both ends: 1 for the same day.
int inclusiveDays(DateTime from, DateTime to) =>
    DateTime.utc(
      to.year,
      to.month,
      to.day,
    ).difference(DateTime.utc(from.year, from.month, from.day)).inDays +
    1;

/// `yyyy-MM-dd`, zero padded, as every query and body date is sent. Written
/// by hand so no locale (intl has none for rw) is involved.
String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Reads a `yyyy-MM-dd` date (the time part, if any, is ignored). Null when
/// missing or malformed.
DateTime? parseIsoDate(Object? value) {
  if (value is! String) return null;
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(value.trim());
  if (match == null) return null;
  final year = int.parse(match[1]!);
  final month = int.parse(match[2]!);
  final day = int.parse(match[3]!);
  if (month < 1 || month > 12 || day < 1 || day > daysInMonth(year, month)) {
    return null;
  }
  return DateTime(year, month, day);
}

const _weekdayKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
const _monthKeys = [
  'jan',
  'feb',
  'mar',
  'apr',
  'may',
  'jun',
  'jul',
  'aug',
  'sep',
  'oct',
  'nov',
  'dec',
];

/// The canvas date formats, with weekday and month names from the ARBs
/// (intl has no rw date symbols). Day and month are never zero padded; a date
/// outside [currentYear] gets its year ("30/12/2025"). [currentYear] is the
/// business date's year; [UmoDateFormat.of] falls back to the phone's.
class UmoDateFormat {
  const UmoDateFormat(this.l10n, {required this.currentYear});

  factory UmoDateFormat.of(BuildContext context, {int? currentYear}) =>
      UmoDateFormat(
        context.l10n,
        currentYear: currentYear ?? DateTime.now().year,
      );

  final AppLocalizations l10n;
  final int currentYear;

  String weekdayShort(DateTime d) =>
      l10n.dateWeekdayShort(_weekdayKeys[d.weekday - 1]);

  /// "Friday": the third one-date tile's name.
  String weekdayLong(DateTime d) =>
      l10n.dateWeekdayLong(_weekdayKeys[d.weekday - 1]);

  String monthShort(int month) => l10n.dateMonthShort(_monthKeys[month - 1]);

  /// "November": wheel cells and month spans.
  String monthLong(int month) => l10n.dateMonthLong(_monthKeys[month - 1]);

  /// "3/11", or "30/12/2025" outside the current year.
  String short(DateTime d) => d.year == currentYear
      ? '${d.day}/${d.month}'
      : '${d.day}/${d.month}/${d.year}';

  /// "Sat 28/11".
  String day(DateTime d) => l10n.dateDayLabel(weekdayShort(d), short(d));

  /// "3/11 – 9/11"; one day prints once ("28/11").
  String range(DateTime from, DateTime to) => isSameDay(from, to)
      ? short(from)
      : l10n.periodRange(short(from), short(to));

  /// The date pill: "3 Nov 2026", always with the year.
  String pill(DateTime d) =>
      l10n.dateDayMonthYear('${d.day}', monthShort(d.month), '${d.year}');
}
