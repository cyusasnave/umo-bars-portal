import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_wheels.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/preset_tiles.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/range_card.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';

export 'package:umo_bars_portal/core/utils/period.dart';
export 'package:umo_bars_portal/core/widgets/date_picker/period_button.dart';
export 'package:umo_bars_portal/core/widgets/date_picker/range_card.dart'
    show YearPickerSection;

/// [UmoDatePickerMode.range]: quick tiles, then the CUSTOM RANGE card (From and
/// To). [UmoDatePickerMode.single]: tiles, then PICK A DATE (one Date row).
/// Years use [showYearPickerSheet].
enum UmoDatePickerMode { range, single }

/// The one date picker (Canvas 0 › Sheets › Date picker; Home's period
/// sheet). Returns the new period, or null when nothing changed (closed,
/// dismissed, or the applied tile tapped again).
///
/// - A tile applies its preset at once and closes.
/// - A row opens its wheel under it (one at a time). The first change shows
///   the sticky "Show 3/11 – 9/11 · 7 days" / "Use Thu 19/11" button; it
///   returns [Period.custom] / [Period.day].
/// - [today] is the business date T (`businessDateProvider`). Wheels run from
///   [min] (1 Jan 2024) to [max] (T); later dates are greyed and spring back.
///   [allowFuture] lifts the upper bound (M8's release dates).
/// - [current] is the applied period: its tile is checked, or for a custom
///   one the card gets the blue ring, and the wheels start on its dates.
///
/// [presets] default to [PeriodPreset.home] (range) or
/// [PeriodPreset.oneDate] (single). [title] defaults to "Period"; a one-date
/// field passes its own name ("Voucher date"). [singleCta] words the
/// one-date button from the day label (default "Use {date}"; the balance
/// sheet passes "Show as of {date}").
Future<Period?> showDatePickerSheet(
  BuildContext context, {
  required Period? current,
  required DateTime today,
  UmoDatePickerMode mode = UmoDatePickerMode.range,
  List<PeriodPreset>? presets,
  String? title,
  DateTime? min,
  DateTime? max,
  bool allowFuture = false,
  String Function(String dayLabel)? singleCta,
}) {
  final l10n = context.l10n;
  final t = dateOnly(today);
  return showUmoSheet<Period>(
    context,
    title:
        title ??
        (mode == UmoDatePickerMode.range
            ? l10n.periodSheetTitle
            : l10n.periodDate),
    builder: (context, controller) => _DatePickerBody(
      controller: controller,
      mode: mode,
      current: current,
      today: t,
      presets:
          presets ??
          (mode == UmoDatePickerMode.range
              ? PeriodPreset.home
              : PeriodPreset.oneDate),
      min: dateOnly(min ?? kFirstPickerDate),
      max: allowFuture ? null : dateOnly(max ?? t),
      singleCta: singleCta,
    ),
  );
}

/// The year filter (Canvas 0 "Date picker · year"): a [title] sheet ("Filter")
/// with the YEAR card, its wheel already open ("Any year", then the business
/// year back to 2024), and the "Apply filters" button. Returns null when
/// closed without applying.
Future<YearPick?> showYearPickerSheet(
  BuildContext context, {
  required YearPick current,
  required int currentYear,
  required String title,
  int minYear = 2024,
  bool allowAny = true,
  String? applyLabel,
}) {
  return showUmoSheet<YearPick>(
    context,
    title: title,
    builder: (context, controller) => _YearPickerBody(
      controller: controller,
      current: current,
      maxYear: currentYear,
      minYear: minYear,
      allowAny: allowAny,
      applyLabel: applyLabel,
    ),
  );
}

enum _Field { from, to }

class _DatePickerBody extends StatefulWidget {
  const _DatePickerBody({
    required this.controller,
    required this.mode,
    required this.current,
    required this.today,
    required this.presets,
    required this.min,
    required this.max,
    required this.singleCta,
  });

  final ScrollController controller;
  final UmoDatePickerMode mode;
  final Period? current;
  final DateTime today;
  final List<PeriodPreset> presets;
  final DateTime min;
  final DateTime? max;
  final String Function(String dayLabel)? singleCta;

  @override
  State<_DatePickerBody> createState() => _DatePickerBodyState();
}

class _DatePickerBodyState extends State<_DatePickerBody> {
  late DateTime _from;
  late DateTime _to;
  _Field? _open;
  bool _dirty = false;
  final _fromWheel = GlobalKey();
  final _toWheel = GlobalKey();

  bool get _single => widget.mode == UmoDatePickerMode.single;

  DateTime _clamp(DateTime d) => clampDay(d, min: widget.min, max: widget.max);

  @override
  void initState() {
    super.initState();
    // This month / This year run past T; the wheels start on what they allow.
    final applied = widget.current;
    final open = applied == null || applied.isOpenEnded;
    _to = _clamp(open ? widget.today : applied.to!);
    _from = _single
        ? _to
        : earlierDay(_clamp(open ? widget.today : applied.from!), _to);
  }

  void _toggle(_Field field) {
    setState(() => _open = _open == field ? null : field);
    if (_open == field) _reveal(field == _Field.from ? _fromWheel : _toWheel);
  }

  /// Scrolls an opening wheel into view when the sheet is already at its
  /// tallest.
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

  void _setFrom(DateTime d) => setState(() {
    _from = d;
    if (compareDays(d, _to) > 0) _to = d;
    _dirty = true;
  });

  void _setTo(DateTime d) => setState(() {
    _to = d;
    if (_single || compareDays(d, _from) < 0) _from = d;
    _dirty = true;
  });

  void _pick(PeriodPreset preset) {
    final applied = widget.current?.preset == preset;
    Navigator.of(context)
        .pop(applied ? null : Period.preset(preset, widget.today));
  }

  Widget _tile(PeriodPreset preset, UmoDateFormat f) {
    final period = Period.preset(preset, widget.today);
    return PresetTile(
      label: period.name(f)!,
      span: period.span(f),
      selected: widget.current?.preset == preset,
      onTap: () => _pick(preset),
    );
  }

  void _apply() {
    Navigator.of(context)
        .pop(_single ? Period.day(_to) : Period.custom(_from, _to));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final f = UmoDateFormat(l10n, currentYear: widget.today.year);
    final appliedCustom = (widget.current?.isCustom ?? false) && !_dirty;

    final tiles = [for (final preset in widget.presets) _tile(preset, f)];

    final card = RangeCard(
      applied: appliedCustom,
      children: [
        if (!_single) ...[
          DatePillRow(
            label: l10n.periodFrom,
            value: f.pill(_from),
            open: _open == _Field.from,
            onTap: () => _toggle(_Field.from),
          ),
          WheelReveal(
            key: _fromWheel,
            open: _open == _Field.from,
            child: DateWheels(
              value: _from,
              onChanged: _setFrom,
              semanticLabel: l10n.periodFromDateA11y,
              min: widget.min,
              max: widget.max,
            ),
          ),
        ],
        DatePillRow(
          label: _single ? l10n.periodDate : l10n.periodTo,
          value: f.pill(_to),
          open: _open == _Field.to,
          onTap: () => _toggle(_Field.to),
          divider: !_single,
        ),
        WheelReveal(
          key: _toWheel,
          open: _open == _Field.to,
          child: DateWheels(
            value: _to,
            onChanged: _setTo,
            semanticLabel: _single ? l10n.periodDate : l10n.periodToDateA11y,
            min: widget.min,
            max: widget.max,
          ),
        ),
      ],
    );

    final header = _single ? l10n.periodPickADate : l10n.periodCustomRange;
    final cta = _single
        ? (widget.singleCta ?? l10n.periodUseDate)(f.day(_to))
        : l10n.periodShowRange(f.range(_from, _to), inclusiveDays(_from, _to));

    return _PickerLayout(
      controller: widget.controller,
      gap: 24,
      footer: _dirty ? UmoButton(label: cta, onPressed: _apply) : null,
      children: [
        if (tiles.isNotEmpty)
          PresetTileGrid(semanticLabel: l10n.periodQuickA11y, children: tiles),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            UmoSectionHeader(
              header,
              caps: true,
              padding: const EdgeInsets.symmetric(horizontal: 4),
            ),
            card,
          ],
        ),
      ],
    );
  }
}

class _YearPickerBody extends StatefulWidget {
  const _YearPickerBody({
    required this.controller,
    required this.current,
    required this.maxYear,
    required this.minYear,
    required this.allowAny,
    required this.applyLabel,
  });

  final ScrollController controller;
  final YearPick current;
  final int maxYear;
  final int minYear;
  final bool allowAny;
  final String? applyLabel;

  @override
  State<_YearPickerBody> createState() => _YearPickerBodyState();
}

class _YearPickerBodyState extends State<_YearPickerBody> {
  late int? _year =
      widget.current.year ?? (widget.allowAny ? null : widget.maxYear);

  @override
  Widget build(BuildContext context) {
    return _PickerLayout(
      controller: widget.controller,
      gap: 22,
      footer: UmoButton(
        label: widget.applyLabel ?? context.l10n.periodApplyFilters,
        onPressed: () => Navigator.of(context).pop(YearPick(_year)),
      ),
      children: [
        YearPickerSection(
          value: _year,
          onChanged: (year) => setState(() => _year = year),
          maxYear: widget.maxYear,
          minYear: widget.minYear,
          allowAny: widget.allowAny,
        ),
      ],
    );
  }
}

/// The sheet body (4 16, gap [gap]) over a sticky footer that fades and
/// grows in when it appears. The body ends 34 pt above the home indicator
/// without a footer and 8 pt above it with one. The scroll view keeps its
/// place in the tree when the footer comes, so a wheel being turned is not
/// rebuilt.
class _PickerLayout extends StatelessWidget {
  const _PickerLayout({
    required this.controller,
    required this.gap,
    required this.children,
    this.footer,
  });

  final ScrollController controller;
  final double gap;
  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: AnimatedPadding(
              duration: reduced ? Duration.zero : UmoMotion.select,
              curve: UmoMotion.ease,
              padding: EdgeInsets.only(
                bottom: footer != null ? 8 : umoSheetBottomMargin(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: gap,
                children: children,
              ),
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: reduced ? Duration.zero : UmoMotion.select,
          switchInCurve: UmoMotion.ease,
          switchOutCurve: UmoMotion.easeIn,
          transitionBuilder: (child, animation) => SizeTransition(
            sizeFactor: animation,
            alignment: Alignment.topLeft,
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: footer == null
              ? const SizedBox(key: ValueKey(false), width: double.infinity)
              : UmoSheetFooter(key: const ValueKey(true), child: footer!),
        ),
      ],
    );
  }
}
