import 'package:flutter/widgets.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_picker_sheet.dart';

/// The one-date picker titled "Voucher date": Today, Yesterday and the day
/// before as tiles, then the wheel up to T (no future days). Returns the
/// day picked, or null when nothing changed.
Future<DateTime?> showVoucherDateSheet(
  BuildContext context, {
  required DateTime date,
  required DateTime today,
}) async {
  final picked = await showDatePickerSheet(
    context,
    current: voucherPeriodOf(date, today),
    today: today,
    mode: UmoDatePickerMode.single,
    title: context.l10n.voucherDate,
  );
  return picked?.from;
}

/// [date] as the one-date picker's applied value: its tile for T, T−1 and
/// T−2, otherwise the picked day.
Period voucherPeriodOf(DateTime date, DateTime today) {
  for (final preset in PeriodPreset.oneDate) {
    final range = preset.rangeFor(today);
    if (range != null && isSameDay(range.from, date)) {
      return Period.preset(preset, today);
    }
  }
  return Period.day(date);
}

/// The field's value: "Today · Sat 28/11", "Yesterday · Fri 27/11", else
/// "Thu 26/11" (POS wording); [receivedTime] adds " · received 17:40".
String voucherDateText(
  UmoDateFormat f,
  DateTime date,
  DateTime today, {
  String? receivedTime,
}) {
  final name = voucherDateName(f, date, today);
  final day = f.day(date);
  final text = name == null ? day : f.l10n.periodLabel(name, day);
  return receivedTime == null
      ? text
      : f.l10n.periodLabel(text, f.l10n.purchaseReceivedAt(receivedTime));
}

/// "Today" / "Yesterday", or null for an earlier day.
String? voucherDateName(UmoDateFormat f, DateTime date, DateTime today) {
  if (isSameDay(date, today)) return f.l10n.periodToday;
  if (isSameDay(date, addDays(today, -1))) return f.l10n.periodYesterday;
  return null;
}
