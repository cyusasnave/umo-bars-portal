import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';

enum ChipTone {
  /// #F4F4F5 / #52525B ("Client").
  neutral,

  /// #FEF2F2 / #B91C1C ("Out of stock" with `block`).
  danger,

  /// #FFFBEB / #B45309 ("Server").
  warning,

  /// #EFF6FF / #1D4ED8.
  info,

  /// #ECFDF3 / #166534.
  success,
}

/// A 22 pt status pill, radius 11, 12/16 600 (13 pt inside stock rows), with
/// an optional 14 pt glyph (padding then 0 8 0 6). Never wraps.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    this.icon,
    this.tone = ChipTone.neutral,
    this.fontSize = 12,
  });

  final String label;
  final IconData? icon;
  final ChipTone tone;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (tone) {
      ChipTone.neutral => (UmoColors.tile, UmoColors.textSecondary),
      ChipTone.danger => (UmoColors.dangerSubtle, UmoColors.danger),
      ChipTone.warning => (UmoColors.warningSubtle, UmoColors.glyphAmber),
      ChipTone.info => (UmoColors.primarySubtle, UmoColors.primaryPressed),
      ChipTone.success => (UmoColors.successSubtle, UmoColors.success),
    };
    return Container(
      constraints: const BoxConstraints(minHeight: 22),
      padding: EdgeInsets.fromLTRB(icon == null ? 8 : 6, 2, 8, 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(UmoRadius.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          if (icon != null)
            ExcludeSemantics(child: Icon(icon, size: 14, color: fg)),
          Text(
            label,
            softWrap: false,
            style: UmoType.chip.copyWith(
              color: fg,
              fontSize: fontSize,
              height: (fontSize + 4) / fontSize,
            ),
          ),
        ],
      ),
    );
  }
}
