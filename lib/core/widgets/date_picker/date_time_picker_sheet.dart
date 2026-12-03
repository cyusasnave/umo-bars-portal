import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_wheels.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/preset_tiles.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/range_card.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';

/// What [showDateTimePickerSheet] returns: the picked wall-clock date and
/// time, or `at: null` for "No end date".
typedef DateTimePick = ({DateTime? at});

/// The date-and-time sheet (Canvas 8 VerDate: a version's Effective from /
/// to). [title] names the field. Returns null when closed without "Use".
///
/// - Tiles Today and Tomorrow (device date [today]) set the date and keep
///   the time; with [allowNoEnd], "No end date" · "Keeps applying" too.
///   Tiles never close the sheet; the "Use …" button always shows.
/// - PICK A DATE AND TIME: the Date row opens day/month/year wheels (2024 to
///   [today]'s year + 4, future dates allowed), the Time row hour and
///   minute wheels (minutes in 5-minute steps; a stored off-step minute is
///   kept until that wheel moves). One wheel open at a time.
/// - [current] is the field's value; without one the wheels start on
///   [initial] (default [today] 08:00). Without [allowNoEnd] the Date wheel
///   always opens; with it nothing is open, and "No end date" is checked
///   when [current] is null. Opening a row or moving a wheel unchecks "No
///   end date".
Future<DateTimePick?> showDateTimePickerSheet(
  BuildContext context, {
  required String title,
  required DateTime? current,
  required DateTime today,
  bool allowNoEnd = false,
  DateTime? initial,
}) {
  final t = dateOnly(today);
  return showUmoSheet<DateTimePick>(
    context,
    title: title,
    builder: (context, controller) => _DateTimeBody(
      controller: controller,
      current: current,
      today: t,
      allowNoEnd: allowNoEnd,
      initial: initial ?? t.add(const Duration(hours: 8)),
    ),
  );
}

enum _Open { date, time }

class _DateTimeBody extends StatefulWidget {
  const _DateTimeBody({
    required this.controller,
    required this.current,
    required this.today,
    required this.allowNoEnd,
    required this.initial,
  });

  final ScrollController controller;
  final DateTime? current;
  final DateTime today;
  final bool allowNoEnd;
  final DateTime initial;

  @override
  State<_DateTimeBody> createState() => _DateTimeBodyState();
}

class _DateTimeBodyState extends State<_DateTimeBody> {
  late final DateTime _min = dateOnly(kFirstPickerDate);
  late final DateTime _max = DateTime(widget.today.year + 4, 12, 31);

  late DateTime _date;
  late int _hour;
  late int _minute;
  late bool _noEnd;
  _Open? _open;
  final _dateWheel = GlobalKey();
  final _timeWheel = GlobalKey();

  @override
  void initState() {
    super.initState();
    final start = widget.current ?? widget.initial;
    _date = clampDay(dateOnly(start), min: _min, max: _max);
    _hour = start.hour;
    _minute = start.minute;
    _noEnd = widget.allowNoEnd && widget.current == null;
    if (!widget.allowNoEnd) _open = _Open.date;
  }

  DateTime get _value =>
      DateTime(_date.year, _date.month, _date.day, _hour, _minute);

  void _toggle(_Open row) {
    setState(() {
      _open = _open == row ? null : row;
      _noEnd = false;
    });
    if (_open == row) _reveal(row == _Open.date ? _dateWheel : _timeWheel);
  }

  /// Scrolls an opening wheel into view when the sheet is already at its
  /// tallest.
  void _reveal(GlobalKey key) {
    Future<void>.delayed(UmoMotion.expand, () {
      final target = key.currentContext;
      if (!mounted || target == null || !target.mounted) return;
      Scrollable.ensureVisible(
        target,
        duration: UmoMotion.reduced(context) ? Duration.zero : UmoMotion.expand,
        curve: UmoMotion.ease,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  void _setDate(DateTime d) => setState(() {
    _date = d;
    _noEnd = false;
  });

  void _setTime(int hour, int minute) => setState(() {
    _hour = hour;
    _minute = minute;
    _noEnd = false;
  });

  void _pickDay(DateTime day) => setState(() {
    _date = day;
    _noEnd = false;
  });

  void _pickNoEnd() => setState(() {
    _noEnd = true;
    _open = null;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final f = UmoDateFormat(l10n, currentYear: widget.today.year);
    final tomorrow = addDays(widget.today, 1);
    final value = _value;
    final time = f.time(value);

    final tiles = [
      PresetTile(
        label: l10n.periodToday,
        span: f.day(widget.today),
        selected: !_noEnd && isSameDay(_date, widget.today),
        onTap: () => _pickDay(widget.today),
      ),
      PresetTile(
        label: l10n.staffDateTimeTomorrow,
        span: f.day(tomorrow),
        selected: !_noEnd && isSameDay(_date, tomorrow),
        onTap: () => _pickDay(tomorrow),
      ),
      if (widget.allowNoEnd)
        PresetTile(
          label: l10n.staffVersionNoEndDate,
          span: l10n.staffDateTimeKeepsApplying,
          selected: _noEnd,
          onTap: _pickNoEnd,
        ),
    ];

    final dateRow = DatePillRow(
      label: l10n.staffDateTimeDate,
      value: f.pill(_date),
      open: _open == _Open.date,
      onTap: () => _toggle(_Open.date),
    );

    final card = RangeCard(
      children: [
        // Read with the month in full: "Date, 7 December 2026".
        Semantics(
          container: true,
          button: true,
          expanded: _open == _Open.date,
          label: l10n.staffDateTimeRowA11y(
            l10n.staffDateTimeDate,
            l10n.dateDayMonthYear(
              '${_date.day}',
              f.monthLong(_date.month),
              '${_date.year}',
            ),
          ),
          onTap: () => _toggle(_Open.date),
          excludeSemantics: true,
          child: dateRow,
        ),
        WheelReveal(
          key: _dateWheel,
          open: _open == _Open.date,
          child: DateWheels(
            value: _date,
            onChanged: _setDate,
            semanticLabel: l10n.staffDateTimeDate,
            min: _min,
            max: _max,
          ),
        ),
        DatePillRow(
          label: l10n.staffDateTimeTime,
          value: time,
          open: _open == _Open.time,
          onTap: () => _toggle(_Open.time),
          divider: true,
        ),
        WheelReveal(
          key: _timeWheel,
          open: _open == _Open.time,
          child: TimeWheels(
            hour: _hour,
            minute: _minute,
            onChanged: _setTime,
            semanticLabel: l10n.staffDateTimeTime,
          ),
        ),
      ],
    );

    final cta = _noEnd
        ? l10n.staffDateTimeUseNoEnd
        : l10n.periodUseDate(l10n.staffDateTimeValue(f.day(value), time));

    return UmoSheetBody(
      controller: widget.controller,
      footer: UmoButton(
        label: cta,
        onPressed: () =>
            Navigator.of(context)
                .pop<DateTimePick>((at: _noEnd ? null : value)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: [
          PresetTileGrid(
            semanticLabel: l10n.staffDateTimeQuickDates,
            children: tiles,
          ),
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.staffVersionPickDateTime,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                UmoSectionHeader(
                  l10n.staffVersionPickDateTime,
                  caps: true,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
                card,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
