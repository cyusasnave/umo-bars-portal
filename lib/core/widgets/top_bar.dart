import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/count_badge.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';

/// Tab-root bar: the Umo mark at the left, a centred title, actions at the
/// right. The side columns are 104 pt so two circle buttons (48 + 8 + 48) fit.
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

  static const sideColumn = 104.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: UmoSpace.gutter),
        child: Row(
          children: [
            SizedBox(
              width: sideColumn,
              child: Align(
                alignment: Alignment.centerLeft,
                child: leading ?? const UmoMark(),
              ),
            ),
            Expanded(
              // Stays whole inside the middle column, clear of the actions.
              child: Semantics(
                header: true,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: UmoType.screenTitle,
                    maxLines: 1,
                    softWrap: false,
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.35),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: sideColumn,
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

/// White 48 pt circle button for bar actions (out of stock, settings). A
/// [count] adds the red badge at top −3 / right −3; put the count in [label]
/// too ("Out of stock, 6 products"), as the badge is hidden from screen
/// readers.
class UmoCircleButton extends StatelessWidget {
  const UmoCircleButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.count,
  }) : _compact = false;

  /// The pushed-bar action of Canvases 4–8 (Clients' "+ New client"): a
  /// 44 pt white circle with the same shadow and a 22 pt #09090B glyph,
  /// pressed 0.94, inside a 48 pt target. No badge.
  const UmoCircleButton.compact({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  }) : count = null,
       _compact = true;

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int? count;
  final bool _compact;

  @override
  Widget build(BuildContext context) {
    if (_compact) {
      return Pressable(
        onTap: onTap,
        scale: 0.94,
        haptic: UmoHaptic.light,
        semanticLabel: label,
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: UmoColors.surface,
                shape: BoxShape.circle,
                boxShadow: UmoShadow.circleButton,
              ),
              child: Icon(icon, size: 22, color: UmoColors.text),
            ),
          ),
        ),
      );
    }
    return Pressable(
      onTap: onTap,
      scale: 0.95,
      haptic: UmoHaptic.light,
      semanticLabel: label,
      excludeSemantics: true,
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
            if (count != null)
              Positioned(top: -3, right: -3, child: CountBadge(count: count!)),
          ],
        ),
      ),
    );
  }
}

/// The frosted round back button on pushed screens: 48 pt target, 44 pt
/// circle (56/56 at the largest text sizes), pressed 0.92 and a brighter fill.
class UmoBackButton extends StatefulWidget {
  const UmoBackButton({super.key, this.onTap, this.label});

  final VoidCallback? onTap;

  /// "Back to Home", "Back to Settings"; defaults to "Back".
  final String? label;

  @override
  State<UmoBackButton> createState() => _UmoBackButtonState();
}

class _UmoBackButtonState extends State<UmoBackButton> {
  static const _press = Duration(milliseconds: 120);
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  void _tap() {
    UmoHaptic.light.play();
    final onTap = widget.onTap;
    if (onTap != null) {
      onTap();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    final large = MediaQuery.textScalerOf(context).scale(17) > 17 * 1.35;
    final circle = large ? 56.0 : 44.0;
    return Semantics(
      button: true,
      label: widget.label ?? context.l10n.back,
      onTap: _tap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: _tap,
        child: SizedBox.square(
          dimension: large ? 56 : 48,
          child: Center(
            child: AnimatedScale(
              scale: _down && !reduced ? 0.92 : 1,
              duration: _press,
              curve: UmoMotion.ease,
              child: Container(
                width: circle,
                height: circle,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: UmoShadow.backButton,
                ),
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: AnimatedContainer(
                      duration: _press,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(
                          alpha: _down ? 0.75 : 0.5,
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.55),
                        ),
                      ),
                      // The 1 pt inner highlight along the top edge.
                      foregroundDecoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment(0, -0.9),
                          colors: [Color(0xE6FFFFFF), Color(0x00FFFFFF)],
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 2),
                        child: Icon(
                          Symbols.chevron_left_rounded,
                          size: large ? 40 : 30,
                          weight: 500,
                          color: UmoColors.text,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
