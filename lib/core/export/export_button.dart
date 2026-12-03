import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';

/// The list header's Export (.ibtn): `ios_share` 24 #2563EB at the end of a
/// 48 pt target; pressed 0.95. [onTap] gets the button's own context, which
/// the iPad share popover anchors to.
class ExportIconButton extends StatelessWidget {
  const ExportIconButton({super.key, required this.label, required this.onTap});

  /// "Export payments made".
  final String label;
  final ValueChanged<BuildContext> onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => onTap(context),
      scale: 0.95,
      haptic: UmoHaptic.light,
      semanticLabel: label,
      excludeSemantics: true,
      child: const SizedBox.square(
        dimension: 48,
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Icon(
            Symbols.ios_share_rounded,
            size: 24,
            color: UmoColors.primary,
          ),
        ),
      ),
    );
  }
}
