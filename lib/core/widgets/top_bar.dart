import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';

/// Tab-root bar: the Umo mark at the left, a centred title, actions at the right.
class UmoTopBar extends StatelessWidget {
  const UmoTopBar({
    super.key,
    required this.title,
    this.leading,
    this.trailing = const [],
  });

  final String title;

  /// Defaults to the Umo mark; pass [UmoBackButton] on pushed screens.
  final Widget? leading;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: UmoSpace.gutter),
        child: Row(
          children: [
            SizedBox(
              width: 100,
              child: Align(
                alignment: Alignment.centerLeft,
                child: leading ?? const UmoMark(),
              ),
            ),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: UmoType.screenTitle,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                ),
              ),
            ),
            SizedBox(
              width: 100,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: UmoSpace.sm,
                children: trailing,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The blue UM with the gold sun, 40 pt tall, decorative.
class UmoMark extends StatelessWidget {
  const UmoMark({super.key, this.height = 40});

  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Image.asset('assets/brand/mark.png', height: height),
    );
  }
}

/// White 48 pt circle button used for bar actions (settings, bell, add).
class UmoCircleButton extends StatelessWidget {
  const UmoCircleButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.95,
      haptic: UmoHaptic.light,
      semanticLabel: label,
      child: Container(
        width: 48,
        height: 48,
        decoration: const BoxDecoration(
          color: UmoColors.surface,
          shape: BoxShape.circle,
          boxShadow: UmoShadow.circleButton,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Icon(icon, size: 22, color: UmoColors.text),
            if (badge != null)
              Positioned(
                top: 4,
                right: 2,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 20),
                  height: 20,
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDC2626),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: UmoColors.surface, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    badge!,
                    style: UmoType.caption.copyWith(
                      color: UmoColors.onPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                      height: 1,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The translucent round back button on pushed screens.
class UmoBackButton extends StatelessWidget {
  const UmoBackButton({super.key, this.onTap, this.label});

  final VoidCallback? onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap ?? () => Navigator.of(context).maybePop(),
      scale: 0.92,
      semanticLabel: label ?? context.l10n.back,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: ClipOval(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.55)),
                ),
                child: const Icon(
                  Symbols.chevron_left_rounded,
                  size: 30,
                  weight: 500,
                  color: UmoColors.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
