import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';

/// Quick tiles in two equal columns, 8 pt apart; tiles in a row share its
/// height and an odd last tile sits alone in the left column. At the
/// accessibility text sizes they stack in one column so names wrap between
/// words. Read as a radio group ("Quick periods").
class PresetTileGrid extends StatelessWidget {
  const PresetTileGrid({
    super.key,
    required this.children,
    required this.semanticLabel,
  });

  final List<Widget> children;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.textScalerOf(context).scale(17) > 17 * 1.35;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.radioGroup,
      label: semanticLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (large)
            ...children
          else
            for (var i = 0; i < children.length; i += 2)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    Expanded(child: children[i]),
                    Expanded(
                      child: i + 1 < children.length
                          ? children[i + 1]
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

/// A quick period (".ptile"): 60 pt, radius 14, #F4F4F5; the name 16/21 600
/// over its span 13/18. Selected: #EFF6FF with a 1.5 pt blue inset ring, text
/// #1D4ED8 and a filled check top right. One tap applies it. The fill
/// darkens while held, so it still answers with Reduce Motion (no scale).
class PresetTile extends StatelessWidget {
  const PresetTile({
    super.key,
    required this.label,
    required this.span,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String span;
  final bool selected;
  final VoidCallback onTap;

  static const _radius = BorderRadius.all(
    Radius.circular(UmoRadius.presetTile),
  );

  // Held fills, one step darker than the rest fills.
  static const _tilePressed = UmoColors.hairline;
  static const _selectedPressed = UmoColors.spinnerTrack;

  @override
  Widget build(BuildContext context) {
    final ink = selected ? UmoColors.primaryPressed : null;
    return Pressable(
      onTap: onTap,
      haptic: UmoHaptic.selection,
      button: false,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      semanticLabel: context.l10n.labelValueA11y(label, span),
      excludeSemantics: true,
      color: selected ? UmoColors.primarySubtle : UmoColors.tile,
      pressedColor: selected ? _selectedPressed : _tilePressed,
      borderRadius: _radius,
      child: AnimatedContainer(
        duration: UmoMotion.select,
        curve: UmoMotion.ease,
        constraints: const BoxConstraints(minHeight: 60),
        foregroundDecoration: BoxDecoration(
          borderRadius: _radius,
          border: Border.all(
            color: selected
                ? UmoColors.primary
                : UmoColors.primary.withValues(alpha: 0),
            width: 1.5,
          ),
        ),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    // Keeps the name clear of the check when it wraps.
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 18),
                      child: AnimatedDefaultTextStyle(
                        duration: UmoMotion.select,
                        style: UmoType.presetLabel.copyWith(color: ink),
                        child: Text(label),
                      ),
                    ),
                    AnimatedDefaultTextStyle(
                      duration: UmoMotion.select,
                      style: UmoType.presetSpan.copyWith(color: ink),
                      child: Text(span),
                    ),
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              top: 10,
              end: 10,
              child: AnimatedOpacity(
                opacity: selected ? 1 : 0,
                duration: UmoMotion.select,
                child: const Icon(
                  Symbols.check_circle_rounded,
                  fill: 1,
                  size: 20,
                  color: UmoColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
