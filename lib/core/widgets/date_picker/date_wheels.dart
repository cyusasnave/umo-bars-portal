import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';

const double _rowExtent = 36;
const double _wheelHeight = 180;

/// Day, month and year wheels for one date (Canvas 0 ".wheel"): day 64 pt
/// right-aligned, month flexible, year 84 pt; day and month loop, years run
/// from [min]'s year. Dates after [max] (or before [min]) are greyed; landing
/// on one springs back. [onChanged] gets the clamped date once a column
/// settles. Each column is one adjustable control for screen readers.
class DateWheels extends StatelessWidget {
  const DateWheels({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.min,
    this.max,
  });

  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  /// The group's name: "From date", "To date", "Date".
  final String semanticLabel;
  final DateTime? min;

  /// Null allows any future date.
  final DateTime? max;

  void _emit(int year, int month, int day) {
    final date = DateTime(year, month, math.min(day, daysInMonth(year, month)));
    onChanged(clampDay(date, min: min, max: max));
  }

  bool _outside(DateTime first, DateTime last) =>
      (max != null && compareDays(first, max!) > 0) ||
      (min != null && compareDays(last, min!) < 0);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final f = UmoDateFormat.of(context);
    final y = value.year;
    final m = value.month;
    final d = value.day;
    final firstYear = (min ?? kFirstPickerDate).year;
    // Two greyed years after the last one allowed, as the board draws them.
    final lastYear = math.max(y, max?.year ?? y + 3) + 2;
    final days = daysInMonth(y, m);

    return _WheelFrame(
      semanticLabel: semanticLabel,
      children: [
        SizedBox(
          width: 64,
          child: _WheelColumn(
            count: days,
            looping: true,
            selected: d - 1,
            textOf: (i) => '${i + 1}',
            isUnavailable: (i) {
              final day = DateTime(y, m, i + 1);
              return _outside(day, day);
            },
            onSelected: (i) => _emit(y, m, i + 1),
            semanticLabel: l10n.periodDay,
            alignment: Alignment.centerRight,
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 8),
            child: _WheelColumn(
              count: 12,
              looping: true,
              selected: m - 1,
              textOf: (i) => f.monthLong(i + 1),
              isUnavailable: (i) =>
                  _outside(DateTime(y, i + 1), DateTime(y, i + 2, 0)),
              onSelected: (i) => _emit(y, i + 1, d),
              semanticLabel: l10n.periodMonth,
            ),
          ),
        ),
        SizedBox(
          width: 84,
          child: _WheelColumn(
            count: lastYear - firstYear + 1,
            selected: y - firstYear,
            textOf: (i) => '${firstYear + i}',
            isUnavailable: (i) => _outside(
              DateTime(firstYear + i),
              DateTime(firstYear + i, 12, 31),
            ),
            onSelected: (i) => _emit(firstYear + i, m, d),
            semanticLabel: l10n.periodYear,
          ),
        ),
      ],
    );
  }
}

/// The year mode's single centred wheel: "Any year" (when [allowAny]), then
/// [maxYear] back to [minYear]. [onChanged] gets null for any year.
class YearWheel extends StatelessWidget {
  const YearWheel({
    super.key,
    required this.value,
    required this.onChanged,
    required this.maxYear,
    this.minYear = 2024,
    this.allowAny = true,
  });

  final int? value;
  final ValueChanged<int?> onChanged;
  final int maxYear;
  final int minYear;
  final bool allowAny;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final years = <int?>[
      if (allowAny) null,
      for (var y = maxYear; y >= minYear; y--) y,
    ];
    final selected = math.max(0, years.indexOf(value));
    return _WheelFrame(
      semanticLabel: l10n.periodYear,
      children: [
        Expanded(
          child: _WheelColumn(
            count: years.length,
            selected: selected,
            textOf: (i) => years[i]?.toString() ?? l10n.periodAnyYear,
            onSelected: (i) => onChanged(years[i]),
            semanticLabel: l10n.periodYear,
            alignment: Alignment.center,
            descending: true,
          ),
        ),
      ],
    );
  }
}

/// Hour and minute wheels (Canvas 8 version dates, "Time"): two equal
/// columns in the date wheels' frame, hours 00–23 right-aligned 10 pt from
/// the middle, minutes left-aligned 10 pt from it, both looping. Minutes
/// move in [minuteStep]s; a stored minute off the step (08:07) stays on the
/// wheel until the minute column moves. [onChanged] gets the new hour and
/// minute once a column settles.
class TimeWheels extends StatelessWidget {
  const TimeWheels({
    super.key,
    required this.hour,
    required this.minute,
    required this.onChanged,
    required this.semanticLabel,
    this.minuteStep = 5,
  });

  final int hour;
  final int minute;
  final void Function(int hour, int minute) onChanged;

  /// The group's name ("Time").
  final String semanticLabel;
  final int minuteStep;

  static String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final minutes = [
      for (var m = 0; m < 60; m += minuteStep) m,
      if (minute % minuteStep != 0) minute,
    ]..sort();
    return _WheelFrame(
      semanticLabel: semanticLabel,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 10),
            child: _WheelColumn(
              count: 24,
              looping: true,
              selected: hour,
              textOf: _two,
              onSelected: (h) => onChanged(h, minute),
              semanticLabel: l10n.staffDateTimeHour,
              alignment: Alignment.centerRight,
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 10),
            child: _WheelColumn(
              count: minutes.length,
              looping: true,
              selected: minutes.indexOf(minute),
              textOf: (i) => _two(minutes[i]),
              onSelected: (i) => onChanged(hour, minutes[i]),
              semanticLabel: l10n.staffDateTimeMinute,
            ),
          ),
        ),
      ],
    );
  }
}

/// One centred wheel of times of day ([times], 'HH:mm', ascending; Canvas 7
/// "Day ends at"): it doesn't loop, so the rows past the first and last are
/// blank, and it has no hairline on top (it sits alone in its card). Text
/// is capped at 1.4× while the rows keep their 36 pt pitch. [onChanged]
/// gets the time once the wheel settles; screen readers adjust it one row
/// at a time.
class HourWheel extends StatelessWidget {
  const HourWheel({
    super.key,
    required this.times,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
  });

  final List<String> times;
  final String value;
  final ValueChanged<String> onChanged;

  /// "Hour".
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return _WheelFrame(
      semanticLabel: semanticLabel,
      hairline: false,
      maxTextScale: 1.4,
      children: [
        Expanded(
          child: _WheelColumn(
            count: times.length,
            selected: math.max(0, times.indexOf(value)),
            textOf: (i) => times[i],
            onSelected: (i) => onChanged(times[i]),
            semanticLabel: semanticLabel,
            alignment: Alignment.center,
          ),
        ),
      ],
    );
  }
}

/// 1 pt hairline on top (unless [hairline] is false), then 180 pt (five
/// 36 pt rows) with the #F4F4F5 selection band behind the centre row, 12 pt
/// in from each side.
class _WheelFrame extends StatelessWidget {
  const _WheelFrame({
    required this.semanticLabel,
    required this.children,
    this.hairline = true,
    this.maxTextScale = 1.3,
  });

  final String semanticLabel;
  final List<Widget> children;
  final bool hairline;
  final double maxTextScale;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: maxTextScale,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hairline)
              const ColoredBox(
                color: UmoColors.hairline,
                child: SizedBox(height: 1),
              ),
            SizedBox(
              height: _wheelHeight,
              child: ClipRect(
                child: Stack(
                  children: [
                    Positioned(
                      left: 12,
                      right: 12,
                      top: (_wheelHeight - _rowExtent) / 2,
                      height: _rowExtent,
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          color: UmoColors.tile,
                          borderRadius: BorderRadius.all(
                            Radius.circular(UmoRadius.datePill),
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: children,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One wheel column over values 0 … [count] − 1. It follows the finger,
/// snaps to the band, plays a selection haptic per row passed and reports
/// the value with [onSelected] once it settles. When [selected] changes (or
/// the parent clamps a settled value), it rolls to it in 200 ms.
class _WheelColumn extends StatefulWidget {
  const _WheelColumn({
    required this.count,
    required this.selected,
    required this.textOf,
    required this.onSelected,
    required this.semanticLabel,
    this.isUnavailable,
    this.looping = false,
    this.alignment = Alignment.centerLeft,
    this.descending = false,
  });

  final int count;
  final int selected;
  final String Function(int value) textOf;
  final ValueChanged<int> onSelected;

  /// "Day", "Month", "Year".
  final String semanticLabel;
  final bool Function(int value)? isUnavailable;
  final bool looping;
  final Alignment alignment;

  /// Values run newest first (the year wheel), so "increase" moves up.
  final bool descending;

  @override
  State<_WheelColumn> createState() => _WheelColumnState();
}

class _WheelColumnState extends State<_WheelColumn> {
  late final FixedExtentScrollController _controller =
      FixedExtentScrollController(initialItem: widget.selected);

  /// Set while the wheel moves on its own (spring back, a clamp): no haptics
  /// and no settle report.
  bool _auto = false;

  int get _n => widget.count;

  int _valueAt(int index) =>
      widget.looping ? index % _n : index.clamp(0, _n - 1);

  /// The item index showing [value] nearest to [from] (looping columns repeat
  /// every [_n] items).
  int _indexFor(int value, int from) {
    if (!widget.looping) return value;
    var best = from - from % _n + value;
    for (final candidate in [best - _n, best + _n]) {
      if ((candidate - from).abs() < (best - from).abs()) best = candidate;
    }
    return best;
  }

  @override
  void didUpdateWidget(_WheelColumn old) {
    super.didUpdateWidget(old);
    if (old.count != widget.count && _controller.hasClients) {
      // The day column after a month change: same value, new cycle length.
      _auto = true;
      _controller.jumpToItem(
        _indexFor(widget.selected, _controller.selectedItem),
      );
      _auto = false;
    } else if (old.selected != widget.selected) {
      _syncAfterFrame();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _syncAfterFrame() {
    SchedulerBinding.instance.addPostFrameCallback((_) => _sync());
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  void _sync() {
    if (!mounted || !_controller.hasClients) return;
    if (_controller.position.isScrollingNotifier.value) return;
    final current = _controller.selectedItem;
    if (_valueAt(current) == widget.selected) return;
    _roll(_indexFor(widget.selected, current), auto: true);
  }

  Future<void> _roll(int index, {required bool auto}) async {
    _auto = auto;
    try {
      await _controller.animateToItem(
        index,
        duration: UmoMotion.expand,
        curve: UmoMotion.ease,
      );
    } finally {
      if (mounted && auto) _auto = false;
    }
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    if (notification is ScrollEndNotification && !_auto) {
      final value = _valueAt(_controller.selectedItem);
      if (value != widget.selected) widget.onSelected(value);
      // Springs back when the parent kept (or clamped) another value.
      _syncAfterFrame();
    }
    return true;
  }

  /// A tap on a visible row rolls it onto the band; it then settles like a
  /// drag (haptics per row passed).
  void _tapped(int index) {
    if (!_controller.hasClients || index == _controller.selectedItem) return;
    _roll(index, auto: false);
  }

  String _a11yValue(int value) {
    final text = widget.textOf(value);
    return widget.isUnavailable?.call(value) ?? false
        ? context.l10n.periodUnavailableA11y(text)
        : text;
  }

  int? _step(int delta) {
    final next = widget.selected + (widget.descending ? -delta : delta);
    if (widget.looping) return next % _n;
    return next < 0 || next >= _n ? null : next;
  }

  @override
  Widget build(BuildContext context) {
    final up = _step(1);
    final down = _step(-1);
    final wheel = NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: ListWheelScrollView.useDelegate(
        controller: _controller,
        itemExtent: _rowExtent,
        // A flat wheel: the board styles each row itself rather than
        // drawing a cylinder.
        diameterRatio: 1000,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: (_) {
          if (!_auto) UmoHaptic.selection.play();
        },
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: widget.looping ? null : _n,
          builder: (context, index) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _tapped(index),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final offset = _controller.hasClients
                    ? _controller.offset
                    : widget.selected * _rowExtent;
                final value = _valueAt(index);
                return _WheelCell(
                  text: widget.textOf(value),
                  distance: (index * _rowExtent - offset).abs() / _rowExtent,
                  unavailable: widget.isUnavailable?.call(value) ?? false,
                  alignment: widget.alignment,
                );
              },
            ),
          ),
        ),
      ),
    );
    return Semantics(
      label: widget.semanticLabel,
      value: _a11yValue(widget.selected),
      increasedValue: up == null ? null : _a11yValue(up),
      decreasedValue: down == null ? null : _a11yValue(down),
      onIncrease: up == null ? null : () => widget.onSelected(up),
      onDecrease: down == null ? null : () => widget.onSelected(down),
      child: ExcludeSemantics(child: wheel),
    );
  }
}

/// A row styled by its live distance from the band: 0 → 21 pt #09090B,
/// 1 → 19 pt #71717A at scaleY 0.9, 2 → 17 pt #A1A1AA at 0.78. Unavailable
/// (future) rows fade to #D4D4D8.
class _WheelCell extends StatelessWidget {
  const _WheelCell({
    required this.text,
    required this.distance,
    required this.unavailable,
    required this.alignment,
  });

  final String text;
  final double distance;
  final bool unavailable;
  final Alignment alignment;

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  Widget build(BuildContext context) {
    final t = distance.clamp(0.0, 2.0);
    final near = t <= 1;
    final k = near ? t : t - 1;
    final size = near ? _lerp(21, 19, k) : _lerp(19, 17, k);
    final scaleY = near ? _lerp(1, 0.9, k) : _lerp(0.9, 0.78, k);
    var color = near
        ? Color.lerp(UmoColors.text, UmoColors.textTertiary, k)!
        : Color.lerp(UmoColors.textTertiary, UmoColors.chevron, k)!;
    if (unavailable) {
      color = Color.lerp(color, UmoColors.grabber, (t * 2).clamp(0.0, 1.0))!;
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Align(
        alignment: alignment,
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.diagonal3Values(1, scaleY, 1),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              maxLines: 1,
              softWrap: false,
              style: UmoType.wheelCentre.copyWith(
                fontSize: size,
                height: 1.2,
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
