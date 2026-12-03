import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';

/// The applied chip's 1 pt inner ring (Canvas 3 ".gchip").
const _chipRing = Color(0xFFBFDBFE);

/// The list filter button (".gbtn", final rules): a 44 pt white square,
/// radius 12, the field shadow, `tune` 22 #2563EB, pressed 0.95, no edge in
/// any state. With [count] above 0 a blue count badge sits at −5/−5 with a
/// 2 pt page-colour ring and pops (1 → 1.15 → 1, 250 ms spring) when the
/// count changes; Reduce Motion changes the number in place.
///
/// The box is a 48 pt target with the 44 pt drawing centred (2 pt all
/// round). Screen readers hear "Filter" or "Filter, 2 applied"; the badge
/// itself is hidden.
class FilterButton extends StatelessWidget {
  const FilterButton({
    super.key,
    required this.count,
    required this.onTap,
    this.semanticLabel,
  });

  final int count;
  final VoidCallback onTap;

  /// Defaults to "Filter" / "Filter, {count} applied".
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Pressable(
      onTap: onTap,
      scale: 0.95,
      haptic: UmoHaptic.light,
      semanticLabel:
          semanticLabel ??
          (count > 0
              ? l10n.filterButtonCountA11y(count)
              : l10n.filterButtonA11y),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 48,
        child: Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: UmoColors.surface,
                  borderRadius: BorderRadius.circular(UmoRadius.search),
                  boxShadow: UmoShadow.field,
                ),
                child: const Icon(
                  Symbols.tune_rounded,
                  size: 22,
                  color: UmoColors.primary,
                ),
              ),
              if (count > 0)
                Positioned(top: -5, right: -5, child: _FilterBadge(count)),
            ],
          ),
        ),
      ),
    );
  }
}

/// ".badge": min 20 × 20, radius 10, padding 0 6, #2563EB, white 12/20 700
/// tabular, a 2 pt #EEF1F9 ring.
class _FilterBadge extends StatefulWidget {
  const _FilterBadge(this.count);

  final int count;

  @override
  State<_FilterBadge> createState() => _FilterBadgeState();
}

class _FilterBadgeState extends State<_FilterBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: UmoMotion.badgePop,
  );
  // The spring overshoots, so it shapes each half rather than the whole run.
  late final Animation<double> _scale = TweenSequence([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 1.15,
      ).chain(CurveTween(curve: UmoMotion.spring)),
      weight: 40,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.15,
        end: 1.0,
      ).chain(CurveTween(curve: UmoMotion.ease)),
      weight: 60,
    ),
  ]).animate(_pop);

  @override
  void didUpdateWidget(_FilterBadge old) {
    super.didUpdateWidget(old);
    if (old.count != widget.count && !UmoMotion.reduced(context)) {
      _pop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          constraints: const BoxConstraints(minWidth: 20),
          height: 20,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: UmoColors.primary,
            borderRadius: BorderRadius.circular(10),
            boxShadow: const [
              BoxShadow(color: UmoColors.page, spreadRadius: 2),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            '${widget.count}',
            textScaler: TextScaler.noScaling,
            style: UmoType.chip.copyWith(
              height: 20 / 12,
              fontWeight: FontWeight.w700,
              color: UmoColors.onPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

/// One applied filter: its chip text ("Server: Jean") and how to drop it.
@immutable
class AppliedFilter {
  const AppliedFilter({
    required this.label,
    required this.onRemove,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback onRemove;

  /// Defaults to "Remove filter {label}".
  final String? semanticLabel;
}

/// The applied filters under the search row (".gchip" + "Clear all"): chips
/// 40 pt, radius 10, #EFF6FF with a 1 pt #BFDBFE ring, 15/20 600 #1D4ED8,
/// padding 0 8 0 12, `close` 18 after the label; tapping a chip removes its
/// filter. Then the 40 pt "Clear all" text button (15/600 blue, padding 0 8).
/// Items wrap 8 pt apart.
///
/// Each item is a 48 pt target with its 40 pt drawing centred, so rows of
/// chips sit 8 pt apart and the block reaches 4 pt above the first and below
/// the last line: place it 4 pt further out than the board's margins.
///
/// Keep it in the tree with an empty [filters] list so it closes smoothly
/// (200 ms; Reduce Motion at once); [padding] applies only while it shows.
class AppliedFilterChips extends StatelessWidget {
  const AppliedFilterChips({
    super.key,
    required this.filters,
    required this.onClearAll,
    this.clearAllLabel,
    this.showClearAll = true,
    this.padding = EdgeInsets.zero,
  });

  final List<AppliedFilter> filters;
  final VoidCallback onClearAll;

  /// False on lists with a single filter (Canvas 6) and lists whose board
  /// draws only the chips (Financial accounts).
  final bool showClearAll;

  /// Defaults to "Clear all".
  final String? clearAllLabel;

  final EdgeInsets padding;

  static const hitSlop = 4.0;

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    final l10n = context.l10n;
    return AnimatedSize(
      duration: reduced ? Duration.zero : UmoMotion.expand,
      curve: UmoMotion.ease,
      alignment: Alignment.topCenter,
      child: filters.isEmpty
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: padding,
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final f in filters) _Chip(filter: f),
                    if (showClearAll)
                      _ClearAll(
                        label: clearAllLabel ?? l10n.clearAll,
                        onTap: onClearAll,
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.filter});

  final AppliedFilter filter;

  @override
  Widget build(BuildContext context) {
    final style = UmoType.compactButton.copyWith(
      color: UmoColors.primaryPressed,
    );
    return Pressable(
      onTap: filter.onRemove,
      haptic: UmoHaptic.selection,
      semanticLabel:
          filter.semanticLabel ?? context.l10n.removeFilterA11y(filter.label),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppliedFilterChips.hitSlop,
        ),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 8, 4),
          decoration: BoxDecoration(
            color: UmoColors.primarySubtle,
            borderRadius: BorderRadius.circular(10),
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _chipRing),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              // A long product name wraps, never cut at the row's edge.
              Flexible(child: Text(filter.label, style: style)),
              const Icon(
                Symbols.close_rounded,
                size: 18,
                color: UmoColors.primaryPressed,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClearAll extends StatelessWidget {
  const _ClearAll({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      haptic: UmoHaptic.selection,
      semanticLabel: label,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: UmoType.link,
            ),
          ),
        ),
      ),
    );
  }
}
