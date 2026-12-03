import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_wheels.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/range_card.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';

final _time = RegExp(r'^(\d{1,2}):(\d{2})(?::\d{2}(?:\.\d+)?)?$');

/// A time of day from the API ('4:00', '04:00', '04:00:00') as 'HH:mm',
/// or null when [raw] isn't one (the portal's normalizeCutoffTime).
String? normalizeCutoffTime(String? raw) {
  final match = _time.firstMatch(raw?.trim() ?? '');
  if (match == null) return null;
  final hour = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2)!);
  if (hour > 23 || minute > 59) return null;
  return '${_two(hour)}:${_two(minute)}';
}

/// '05:00'.
String hourLabel(int hour) => '${_two(hour)}:00';

/// The wheel's rows: '00:00' … '23:00', plus [keep] in order when it is a
/// time off the hour ('05:30', saved through the portal), so saving
/// untouched keeps it.
List<String> hourWheelTimes({String? keep}) {
  final times = [for (var h = 0; h < 24; h++) hourLabel(h)];
  final extra = normalizeCutoffTime(keep);
  if (extra != null && !times.contains(extra)) {
    times
      ..add(extra)
      ..sort();
  }
  return times;
}

String _two(int n) => n.toString().padLeft(2, '0');

/// The one-wheel time sheet (Canvas 7 BizDayEnd): [title] ("Day ends at")
/// with Close, a white card holding the [HourWheel] on [current]
/// (00:00–23:00, plus [current] and the saved [keep] when they are off the
/// hour), and the "Use 05:00" button ([cta] words it from the time), shown
/// from the start. Scrolling moves only the sheet's own draft; the button
/// returns it. Close, the scrim or a drag returns null.
Future<String?> showHourPickerSheet(
  BuildContext context, {
  required String current,
  required String title,
  required String wheelLabel,
  required String Function(String time) cta,
  String? keep,
}) {
  final start = normalizeCutoffTime(current) ?? hourLabel(0);
  final times = hourWheelTimes(keep: keep);
  if (!times.contains(start)) {
    times
      ..add(start)
      ..sort();
  }
  return showUmoSheet<String>(
    context,
    title: title,
    builder: (context, controller) => _HourSheetBody(
      controller: controller,
      times: times,
      initial: start,
      wheelLabel: wheelLabel,
      cta: cta,
    ),
  );
}

class _HourSheetBody extends StatefulWidget {
  const _HourSheetBody({
    required this.controller,
    required this.times,
    required this.initial,
    required this.wheelLabel,
    required this.cta,
  });

  final ScrollController controller;
  final List<String> times;
  final String initial;
  final String wheelLabel;
  final String Function(String time) cta;

  @override
  State<_HourSheetBody> createState() => _HourSheetBodyState();
}

class _HourSheetBodyState extends State<_HourSheetBody> {
  late String _draft = widget.initial;

  @override
  Widget build(BuildContext context) {
    return UmoSheetBody(
      controller: widget.controller,
      padding: EdgeInsets.zero.copyWith(left: 16, right: 16),
      footer: UmoButton(
        label: widget.cta(_draft),
        onPressed: () => Navigator.of(context).pop(_draft),
      ),
      child: RangeCard(
        children: [
          HourWheel(
            times: widget.times,
            value: _draft,
            onChanged: (time) => setState(() => _draft = time),
            semanticLabel: widget.wheelLabel,
          ),
        ],
      ),
    );
  }
}
