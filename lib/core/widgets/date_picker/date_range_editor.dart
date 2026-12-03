import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_wheels.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/range_card.dart';

enum _End { from, to }

/// A start/end date card on the page (Canvas 6 Charge to employee: "Start
/// date" / "End date"), built from the date picker's own pieces: the
/// [RangeCard] with two [DatePillRow]s ("1 Nov 2026" pills), one wheel open
/// at a time under its row ([WheelReveal] + [DateWheels]), tapping the open
/// row closes it. Every wheel change applies at once through [onChanged];
/// a start after the end pulls the end along, and back. Days run from
/// [min] (1 Jan 2024) to [max] (the business date; null allows the future).
///
/// While a date is null its pill reads [placeholder] ("Pick a date"). Not
/// [enabled]: 45% opacity (150 ms), no taps, disabled for screen readers
/// too, any open wheel closed. [applied] draws the card's blue ring.
class DateRangeEditor extends StatefulWidget {
  const DateRangeEditor({
    super.key,
    required this.from,
    required this.to,
    required this.onChanged,
    required this.fromLabel,
    required this.toLabel,
    required this.placeholder,
    required this.today,
    this.min,
    this.max,
    this.enabled = true,
    this.applied = false,
  });

  final DateTime? from;
  final DateTime? to;
  final void Function(DateTime from, DateTime to) onChanged;
  final String fromLabel;
  final String toLabel;
  final String placeholder;

  /// The business date T: where an empty wheel starts and which year the
  /// pills leave out.
  final DateTime today;

  /// Defaults to `kFirstPickerDate`.
  final DateTime? min;
  final DateTime? max;
  final bool enabled;
  final bool applied;

  @override
  State<DateRangeEditor> createState() => _DateRangeEditorState();
}

class _DateRangeEditorState extends State<DateRangeEditor> {
  _End? _open;
  final _fromWheel = GlobalKey();
  final _toWheel = GlobalKey();

  DateTime get _min => dateOnly(widget.min ?? kFirstPickerDate);

  DateTime? get _max => widget.max == null ? null : dateOnly(widget.max!);

  DateTime _clamp(DateTime d) => clampDay(d, min: _min, max: _max);

  DateTime get _start => _clamp(widget.from ?? widget.to ?? widget.today);

  DateTime get _end => _clamp(widget.to ?? widget.from ?? widget.today);

  @override
  void didUpdateWidget(DateRangeEditor old) {
    super.didUpdateWidget(old);
    if (!widget.enabled && _open != null) _open = null;
  }

  void _toggle(_End end) {
    setState(() => _open = _open == end ? null : end);
    if (_open == end) _reveal(end == _End.from ? _fromWheel : _toWheel);
  }

  /// Scrolls an opening wheel into view.
  void _reveal(GlobalKey key) {
    Future<void>.delayed(UmoMotion.expand, () {
      final target = key.currentContext;
      if (!mounted || target == null || !target.mounted) return;
      Scrollable.ensureVisible(
        target,
        duration: UmoMotion.expand,
        curve: UmoMotion.ease,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  void _setFrom(DateTime d) {
    final end = _end;
    widget.onChanged(d, compareDays(d, end) > 0 ? d : end);
  }

  void _setTo(DateTime d) {
    final start = _start;
    widget.onChanged(compareDays(d, start) < 0 ? d : start, d);
  }

  Widget _row({
    required String label,
    required DateTime? value,
    required _End end,
    required UmoDateFormat f,
    bool divider = false,
  }) {
    final text = value == null ? widget.placeholder : f.pill(value);
    final row = DatePillRow(
      label: label,
      value: text,
      open: _open == end,
      onTap: () => _toggle(end),
      divider: divider,
    );
    if (widget.enabled) return row;
    return Semantics(
      container: true,
      button: true,
      enabled: false,
      label: context.l10n.labelValueA11y(label, text),
      excludeSemantics: true,
      child: IgnorePointer(child: row),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final f = UmoDateFormat(l10n, currentYear: widget.today.year);
    final reduced = UmoMotion.reduced(context);
    return AnimatedOpacity(
      opacity: widget.enabled ? 1 : 0.45,
      duration: reduced ? Duration.zero : UmoMotion.select,
      curve: UmoMotion.ease,
      child: RangeCard(
        applied: widget.applied,
        children: [
          _row(
            label: widget.fromLabel,
            value: widget.from,
            end: _End.from,
            f: f,
          ),
          WheelReveal(
            key: _fromWheel,
            open: _open == _End.from,
            child: DateWheels(
              value: _start,
              onChanged: _setFrom,
              semanticLabel: widget.fromLabel,
              min: _min,
              max: _max,
            ),
          ),
          _row(
            label: widget.toLabel,
            value: widget.to,
            end: _End.to,
            f: f,
            divider: true,
          ),
          WheelReveal(
            key: _toWheel,
            open: _open == _End.to,
            child: DateWheels(
              value: _end,
              onChanged: _setTo,
              semanticLabel: widget.toLabel,
              min: _min,
              max: _max,
            ),
          ),
        ],
      ),
    );
  }
}
