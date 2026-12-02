import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';

/// One choice of a [SelectionCardGroup] (.selcard: the category Type
/// "Standard · Stock item", a portion size's "How it is measured"): radius
/// 16, white with a 1 pt #E4E4E7 ring, padding 14 44 14 14; the 36 pt
/// #F4F4F5 radius 10 [icon] tile, the 17/22 600 [title] and 14/19 #52525B
/// [subtitle], 12 pt apart. [selected]: #EFF6FF with a 1.5 pt #2563EB ring,
/// the tile #DBEAFE / #1D4ED8 and the filled check_circle (22) at 14/14.
/// Not [enabled]: half opacity. Pressed 0.98. Without an [icon] or
/// [subtitle] it is the title-only card (padding 12).
class SelectionCard extends StatelessWidget {
  const SelectionCard({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.icon,
    this.enabled = true,
    this.semanticHint,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  /// Read after the title ("Holds no product.").
  final String? semanticHint;

  @override
  Widget build(BuildContext context) {
    final duration = UmoMotion.reduced(context)
        ? Duration.zero
        : UmoMotion.select;
    final plain = icon == null && subtitle == null;
    final inset = plain ? 12.0 : 14.0;
    final shape = BorderRadius.circular(UmoRadius.field);
    final card = AnimatedContainer(
      duration: duration,
      curve: UmoMotion.ease,
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(inset, inset, 44, inset),
      decoration: BoxDecoration(
        color: selected ? UmoColors.primarySubtle : UmoColors.surface,
        borderRadius: shape,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: shape,
        border: selected
            ? Border.all(color: UmoColors.primary, width: 1.5)
            : Border.all(color: UmoColors.hairline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          if (icon case final icon?)
            AnimatedContainer(
              duration: duration,
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: selected ? UmoColors.spinnerTrack : UmoColors.tile,
                borderRadius: BorderRadius.circular(UmoRadius.tile),
              ),
              child: Icon(
                icon,
                size: 20,
                color: selected
                    ? UmoColors.primaryPressed
                    : UmoColors.textSecondary,
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: UmoType.bodySemibold),
                if (subtitle case final subtitle?)
                  Text(subtitle, style: UmoType.hint),
              ],
            ),
          ),
        ],
      ),
    );

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: enabled,
      button: true,
      label: [title, ?subtitle].join(', '),
      hint: semanticHint,
      onTap: enabled && onTap != null ? () => _tap() : null,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: Pressable(
          onTap: enabled ? onTap : null,
          scale: 0.98,
          haptic: UmoHaptic.selection,
          button: false,
          child: Stack(
            children: [
              card,
              Positioned(
                top: plain ? 12 : 14,
                right: 14,
                child: AnimatedOpacity(
                  duration: duration,
                  opacity: selected ? 1 : 0,
                  child: const Icon(
                    Symbols.check_circle_rounded,
                    fill: 1,
                    size: 22,
                    color: UmoColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _tap() {
    UmoHaptic.selection.play();
    onTap!();
  }
}

/// [SelectionCard]s 8 pt apart, read as one radio group named
/// [semanticLabel].
class SelectionCardGroup extends StatelessWidget {
  const SelectionCardGroup({
    super.key,
    required this.children,
    this.semanticLabel,
    this.spacing = 8,
  });

  final List<Widget> children;
  final String? semanticLabel;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: spacing,
        children: children,
      ),
    );
  }
}
