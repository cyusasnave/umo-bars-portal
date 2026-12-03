import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';

/// How a [showFilterSheet] ended (null when it was closed: the draft is
/// dropped without asking, as nothing was typed).
sealed class FilterSheetResult<F> {
  const FilterSheetResult(this.draft);

  final F draft;
}

/// "Show N" was tapped: apply [draft].
final class FilterApplied<F> extends FilterSheetResult<F> {
  const FilterApplied(super.draft);
}

/// A section left the sheet to open another one (the Product picker) with
/// [draft] kept; [reason] says which. Reopen the filter sheet with the
/// updated draft from the same [runSheetFlow].
final class FilterHandOff<F> extends FilterSheetResult<F> {
  const FilterHandOff(super.draft, [this.reason]);

  final Object? reason;
}

/// What a filter section builds from: the current [draft], [update] to change
/// it (the count follows), and [handOff] to close the sheet with the draft
/// so a picker can open in its place.
class FilterSheetScope<F> {
  const FilterSheetScope._({
    required this.draft,
    required this.update,
    required this.handOff,
  });

  final F draft;
  final ValueChanged<F> update;
  final void Function([Object? reason]) handOff;
}

/// The filter sheet (Canvas 3 "Filter sales", Canvas 0 SheetFilter): white,
/// header [title] · "Clear all" (#A1A1AA while the draft is [cleared], blue
/// otherwise; empties the draft and keeps the sheet open) · Close; the
/// [sections] 22 pt apart (body padding 4 16 8 16); a pinned button.
///
/// The button recounts after every change: [count] runs 250 ms after the
/// last change with a fresh [CancelToken] (the previous call is cancelled)
/// and should be a size=1 request reading `totalElements`. It reads
/// [showLabel] (`Show 6 sales`), is off at 0 with [noMatchLabel] (`No sales
/// match`), and reads [fallbackLabel] (`Show sales`) and still applies when
/// the count failed or hasn't landed yet. [initialCount] is the list's own
/// total for [initial], so the sheet opens without a request.
///
/// Without [count] (Canvas 6 statements and ledgers) the button never
/// counts: it reads [applyLabel] ("Apply filters", the default), or
/// [clearedApplyLabel] ("Show everything") while the draft is cleared.
/// [showClearAll] false drops the header's "Clear all" (single-choice
/// sheets, where "Any …" clears).
///
/// For a sheet that isn't a list of sections (Canvas 5 "Filter by group"):
/// [top] sits pinned under the header (an in-sheet search), and [body]
/// replaces [sections] inside the scrolling body, padded by [bodyPadding].
/// Pass exactly one of [sections] and [body].
///
/// Resolves to [FilterApplied] with the draft, [FilterHandOff] when a
/// section handed off, or null when closed.
Future<FilterSheetResult<F>?> showFilterSheet<F>(
  BuildContext context, {
  required String title,
  required F initial,
  required F cleared,
  bool Function(F draft)? isCleared,
  List<Widget> Function(BuildContext context, FilterSheetScope<F> scope)?
  sections,
  Widget Function(BuildContext context, FilterSheetScope<F> scope)? body,
  Widget Function(BuildContext context, FilterSheetScope<F> scope)? top,
  EdgeInsets bodyPadding = UmoSheetBody.defaultPadding,
  Future<int> Function(F draft, CancelToken cancelToken)? count,
  String Function(int count)? showLabel,
  String? noMatchLabel,
  String? fallbackLabel,
  int? initialCount,
  String? clearAllLabel,
  String? applyLabel,
  String? clearedApplyLabel,
  bool showClearAll = true,
  bool clearAllInFooter = false,
}) {
  assert(
    (sections == null) != (body == null),
    'Pass exactly one of sections or body.',
  );
  assert(
    count == null ||
        (showLabel != null && noMatchLabel != null && fallbackLabel != null),
    'A counted sheet needs showLabel, noMatchLabel and fallbackLabel.',
  );
  return showUmoSheet<FilterSheetResult<F>>(
    context,
    semanticLabel: title,
    builder: (context, controller) => _FilterSheet<F>(
      controller: controller,
      title: title,
      initial: initial,
      cleared: cleared,
      isCleared: isCleared ?? (draft) => draft == cleared,
      body:
          body ??
          (context, scope) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 22,
            children: sections!(context, scope),
          ),
      top: top,
      bodyPadding: bodyPadding,
      count: count,
      showLabel: showLabel,
      noMatchLabel: noMatchLabel,
      fallbackLabel: fallbackLabel,
      initialCount: initialCount,
      clearAllLabel: clearAllLabel,
      applyLabel: applyLabel,
      clearedApplyLabel: clearedApplyLabel,
      showClearAll: showClearAll,
      clearAllInFooter: clearAllInFooter,
    ),
  );
}

class _FilterSheet<F> extends StatefulWidget {
  const _FilterSheet({
    required this.controller,
    required this.title,
    required this.initial,
    required this.cleared,
    required this.isCleared,
    required this.body,
    required this.top,
    required this.bodyPadding,
    required this.count,
    required this.showLabel,
    required this.noMatchLabel,
    required this.fallbackLabel,
    required this.initialCount,
    required this.clearAllLabel,
    required this.applyLabel,
    required this.clearedApplyLabel,
    required this.showClearAll,
    required this.clearAllInFooter,
  });

  final ScrollController controller;
  final String title;
  final F initial;
  final F cleared;
  final bool Function(F draft) isCleared;
  final Widget Function(BuildContext context, FilterSheetScope<F> scope) body;
  final Widget Function(BuildContext context, FilterSheetScope<F> scope)? top;
  final EdgeInsets bodyPadding;
  final Future<int> Function(F draft, CancelToken cancelToken)? count;
  final String Function(int count)? showLabel;
  final String? noMatchLabel;
  final String? fallbackLabel;
  final int? initialCount;
  final String? clearAllLabel;
  final String? applyLabel;
  final String? clearedApplyLabel;
  final bool showClearAll;

  /// Canvas 8's Customers filter: Clear all sits beside the button instead
  /// of in the header.
  final bool clearAllInFooter;

  @override
  State<_FilterSheet<F>> createState() => _FilterSheetState<F>();
}

class _FilterSheetState<F> extends State<_FilterSheet<F>> {
  late F _draft = widget.initial;

  void _update(F next) => setState(() => _draft = next);

  void _close(FilterSheetResult<F> result) {
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      Navigator.of(context).pop(result);
    }
  }

  Widget _withFooterClear(BuildContext context, Widget show) {
    if (!widget.clearAllInFooter) return show;
    return _FooterWithClear(
      clear: UmoButton(
        label: widget.clearAllLabel ?? context.l10n.clearAll,
        kind: UmoButtonKind.secondary,
        expand: umoLargeText(context),
        onPressed: () => _update(widget.cleared),
      ),
      show: show,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = FilterSheetScope<F>._(
      draft: _draft,
      update: _update,
      handOff: ([reason]) => _close(FilterHandOff<F>(_draft, reason)),
    );
    final cleared = widget.isCleared(_draft);
    final top = widget.top;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UmoSheetHeader(
          title: widget.title,
          action: widget.showClearAll && !widget.clearAllInFooter
              ? UmoSheetTextAction(
                  label: widget.clearAllLabel ?? context.l10n.clearAll,
                  onPressed: cleared ? null : () => _update(widget.cleared),
                )
              : null,
        ),
        ?top?.call(context, scope),
        Flexible(
          child: UmoSheetBody(
            controller: widget.controller,
            padding: widget.bodyPadding,
            footer: _withFooterClear(
              context,
              FilterSheetButton<F>(
              draft: _draft,
              initial: widget.initial,
              initialCount: widget.initialCount,
              count: widget.count,
              showLabel: widget.showLabel,
              noMatchLabel: widget.noMatchLabel,
              fallbackLabel: widget.fallbackLabel,
              applyLabel: cleared && widget.clearedApplyLabel != null
                  ? widget.clearedApplyLabel
                  : widget.applyLabel,
              onApply: () => _close(FilterApplied<F>(_draft)),
              ),
            ),
            child: widget.body(context, scope),
          ),
        ),
      ],
    );
  }
}

/// A filter sheet's pinned button, also for sheets built around their own
/// body (the choice-list sheet). With [count] it recounts [draft] 250 ms
/// after each change (the previous call cancelled): [showLabel] once known,
/// off with [noMatchLabel] at 0, [fallbackLabel] while unknown or failed
/// (still applies); back on [initial] it shows [initialCount] at once.
/// Without [count] it reads [applyLabel] (default "Apply filters").
class FilterSheetButton<F> extends StatefulWidget {
  const FilterSheetButton({
    super.key,
    required this.draft,
    required this.initial,
    required this.onApply,
    this.initialCount,
    this.count,
    this.showLabel,
    this.noMatchLabel,
    this.fallbackLabel,
    this.applyLabel,
  });

  final F draft;
  final F initial;
  final VoidCallback onApply;
  final int? initialCount;
  final Future<int> Function(F draft, CancelToken cancelToken)? count;
  final String Function(int count)? showLabel;
  final String? noMatchLabel;
  final String? fallbackLabel;
  final String? applyLabel;

  @override
  State<FilterSheetButton<F>> createState() => _FilterSheetButtonState<F>();
}

class _FilterSheetButtonState<F> extends State<FilterSheetButton<F>> {
  static const _debounce = Duration(milliseconds: 250);

  late int? _count = widget.draft == widget.initial
      ? widget.initialCount
      : null;
  bool _failed = false;
  Timer? _timer;
  CancelToken? _token;

  @override
  void initState() {
    super.initState();
    if (widget.count != null && _count == null) _recount();
  }

  @override
  void didUpdateWidget(FilterSheetButton<F> old) {
    super.didUpdateWidget(old);
    if (widget.count == null || old.draft == widget.draft) return;
    _timer?.cancel();
    _token?.cancel();
    _token = null;
    // The old draft's figure goes at once: "Show sales" until this one's
    // count lands. Back on the applied filters, the list's own total.
    final known = widget.draft == widget.initial ? widget.initialCount : null;
    _count = known;
    _failed = false;
    if (known == null) _timer = Timer(_debounce, _recount);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _token?.cancel();
    super.dispose();
  }

  Future<void> _recount() async {
    final count = widget.count;
    if (count == null) return;
    final token = CancelToken();
    _token = token;
    try {
      final n = await count(widget.draft, token);
      if (!mounted || !identical(token, _token)) return;
      setState(() {
        _count = n;
        _failed = false;
      });
    } catch (_) {
      if (!mounted || !identical(token, _token)) return;
      setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.count == null) {
      return UmoButton(
        label: widget.applyLabel ?? context.l10n.periodApplyFilters,
        onPressed: widget.onApply,
      );
    }
    final count = _count;
    final noMatch = !_failed && count == 0;
    final label = _failed || count == null
        ? widget.fallbackLabel!
        : noMatch
        ? widget.noMatchLabel!
        : widget.showLabel!(count);
    return Semantics(
      container: true,
      liveRegion: true,
      child: UmoButton(
        label: label,
        onPressed: noMatch ? null : widget.onApply,
      ),
    );
  }
}

/// A picker field inside a filter sheet (the Product row): an outlined white
/// card (radius 16, 1 pt #E4E4E7 inside), min 52 pt, padding 0 12 0 16, a
/// 22 pt #71717A [icon], the [placeholder] in #52525B or the picked [value]
/// in #09090B (wrapping), and a chevron. Pressed #F4F4F5.
class FilterPickerRow extends StatelessWidget {
  const FilterPickerRow({
    super.key,
    required this.placeholder,
    this.value,
    required this.onTap,
    this.icon = Symbols.search_rounded,
    this.semanticLabel,
  });

  final String placeholder;
  final String? value;
  final VoidCallback? onTap;
  final IconData icon;

  /// Defaults to the value, else the placeholder; pass "Product, Any
  /// product" to name the field too.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    final radius = BorderRadius.circular(UmoRadius.rangeCard);
    return Pressable(
      onTap: onTap,
      scale: 1,
      color: UmoColors.surface,
      pressedColor: UmoColors.surfacePressed,
      borderRadius: radius,
      semanticLabel: semanticLabel ?? value ?? placeholder,
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
        // In front, so the 1 pt edge doesn't pad the content.
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: UmoColors.hairline,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Row(
          spacing: 12,
          children: [
            Icon(icon, size: 22, color: UmoColors.textTertiary),
            Expanded(
              child: Text(
                value ?? placeholder,
                style: UmoType.body.copyWith(
                  color: value == null
                      ? UmoColors.textSecondary
                      : UmoColors.text,
                ),
              ),
            ),
            const UmoChevron(),
          ],
        ),
      ),
    );
  }
}

class _FooterWithClear extends StatelessWidget {
  const _FooterWithClear({required this.clear, required this.show});

  final Widget clear;
  final Widget show;

  @override
  Widget build(BuildContext context) {
    if (umoLargeText(context)) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [show, clear],
      );
    }
    return Row(
      spacing: 10,
      children: [
        clear,
        Expanded(child: show),
      ],
    );
  }
}
