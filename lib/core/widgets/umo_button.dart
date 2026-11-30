import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';

enum UmoButtonKind { primary, secondary }

/// 56 pt button. While [loading], it keeps its size, shows a spinner and
/// ignores repeat presses. A null [onPressed] shows the readable disabled state.
class UmoButton extends StatelessWidget {
  const UmoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = UmoButtonKind.primary,
    this.loading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final UmoButtonKind kind;
  final bool loading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final primary = kind == UmoButtonKind.primary;
    final bg = !enabled && !loading
        ? UmoColors.disabledFill
        : (primary ? UmoColors.primary : UmoColors.surface);
    final fg = !enabled && !loading
        ? UmoColors.disabledText
        : (primary ? UmoColors.onPrimary : UmoColors.primaryPressed);

    return Pressable(
      onTap: enabled ? onPressed : null,
      haptic: UmoHaptic.light,
      semanticLabel: label,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(UmoRadius.button),
          border: primary ? null : Border.all(color: UmoColors.hairline),
        ),
        alignment: Alignment.center,
        child: loading
            ? SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(strokeWidth: 2.4, color: fg),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  if (icon != null) Icon(icon, size: 22, color: fg),
                  Flexible(
                    child: ExcludeSemantics(
                      child: Text(
                        label,
                        style: UmoType.button.copyWith(color: fg),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// The red text action for destructive steps, kept away from frequent ones.
class UmoDestructiveLink extends StatelessWidget {
  const UmoDestructiveLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onPressed,
      haptic: UmoHaptic.light,
      semanticLabel: label,
      child: SizedBox(
        height: 48,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            if (icon != null) Icon(icon, size: 22, color: UmoColors.danger),
            ExcludeSemantics(
              child: Text(
                label,
                style: UmoType.body.copyWith(
                  color: UmoColors.danger,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
