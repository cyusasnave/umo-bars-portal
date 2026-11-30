import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/core/widgets/figures.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';

/// Where the button sits: Home puts it at the right edge above the sales
/// card (padding 0 2 0 8); lists put it at the left under their title
/// (Canvas 0 ".periodbtn", padding 0 8 0 0).
enum PeriodButtonPlacement { trailing, leading }

/// The period trigger: blue text "Today · Sat 28/11" with a grey chevron,
/// no fill (17/22 600 #2563EB tabular, expand_more 20 #71717A, gap 4).
/// A custom range shows only its span ("3/11 – 9/11"), All time its name.
///
/// Drawn 44 pt tall on the boards; this box is 48 pt (2 pt more above and
/// below) for the hit area, so place it 2 pt further out than the board's
/// margins. The label cross-fades when the period changes and wraps at the
/// largest text sizes. A null [period] shows a skeleton until T is known.
/// Held, the text and chevron darken (and the button scales unless Reduce
/// Motion is on).
class PeriodButton extends ConsumerWidget {
  const PeriodButton({
    super.key,
    required this.period,
    required this.onTap,
    this.placement = PeriodButtonPlacement.trailing,
    this.fieldLabel,
    this.currentYear,
  }) : label = null,
       semanticLabel = null;

  /// The same button for a value that isn't a [Period] (a year filter:
  /// "Year · 2026", "Any year").
  const PeriodButton.label({
    super.key,
    required String this.label,
    required String this.semanticLabel,
    required this.onTap,
    this.placement = PeriodButtonPlacement.trailing,
  }) : period = null,
       fieldLabel = null,
       currentYear = null;

  final Period? period;
  final VoidCallback onTap;
  final PeriodButtonPlacement placement;

  /// One-date fields prefix their name: "Voucher date · Today · Sun 29/11".
  final String? fieldLabel;

  /// The year dates are relative to; defaults to the business date's.
  final int? currentYear;

  /// Set by [PeriodButton.label] only.
  final String? label;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final trailing = placement == PeriodButtonPlacement.trailing;
    final padding = trailing
        ? const EdgeInsetsDirectional.fromSTEB(8, 2, 2, 2)
        : const EdgeInsetsDirectional.fromSTEB(0, 2, 8, 2);

    var text = label;
    var semantic = semanticLabel;
    final p = period;
    if (text == null && p != null) {
      final year =
          currentYear ??
          ref.watch(businessDateProvider)?.year ??
          DateTime.now().year;
      final f = UmoDateFormat(l10n, currentYear: year);
      final shown = p.label(f);
      final field = fieldLabel;
      text = field == null ? shown : l10n.periodLabel(field, shown);
      semantic = field == null
          ? p.semanticLabel(f)
          : l10n.labelValueA11y(field, shown);
    }

    if (text == null) {
      return SizedBox(
        height: 48,
        child: Padding(
          padding: padding,
          child: Align(
            alignment: trailing
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: const Skeleton(width: 150, height: 18),
          ),
        ),
      );
    }

    final shownText = text;
    return _Held(
      builder: (context, held) => Pressable(
        onTap: onTap,
        semanticLabel: semantic,
        excludeSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: padding,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Flexible(
                  child: ChangingText(
                    shownText,
                    style: held
                        ? UmoType.period.copyWith(
                            color: UmoColors.primaryPressed,
                          )
                        : UmoType.period,
                    textAlign: trailing ? TextAlign.end : TextAlign.start,
                  ),
                ),
                Icon(
                  Symbols.expand_more_rounded,
                  size: 20,
                  color: held
                      ? UmoColors.textSecondary
                      : UmoColors.textTertiary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Whether the button is held, so it can darken its text: [Pressable] only
/// darkens a fill, and this button draws none. A tap recognizer around
/// Pressable's own gets the same down and cancel at the same moments (after
/// the press delay while a scroll competes, cancelled past the slop or when
/// the scroll wins). Being the outer one, it always loses the arena to
/// Pressable's, so the tap still lands there.
class _Held extends StatefulWidget {
  const _Held({required this.builder});

  final Widget Function(BuildContext context, bool held) builder;

  @override
  State<_Held> createState() => _HeldState();
}

class _HeldState extends State<_Held> {
  bool _held = false;

  void _set(bool held) {
    if (_held != held) setState(() => _held = held);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    excludeFromSemantics: true,
    onTapDown: (_) => _set(true),
    onTapUp: (_) => _set(false),
    onTapCancel: () => _set(false),
    child: widget.builder(context, _held),
  );
}
