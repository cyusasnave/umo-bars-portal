import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';

/// The raised light-red square that removes a line (.rmbtn, the last
/// inv.css rule): 40 pt, radius 12, #FEF2F2, the 20 pt #B91C1C [icon]
/// (delete; close for attachments and the open-bottle panel) and the small
/// raised shadow; pressed 0.95, light haptic. [compact] is the open-bottle
/// panel's 36 pt, radius 10 square. It lays out at the drawn size and takes
/// touches 48 pt wide around it ([HitSlop]).
class RemoveButton extends StatelessWidget {
  const RemoveButton({
    super.key,
    required this.semanticLabel,
    required this.onTap,
    this.icon = Symbols.delete_rounded,
    this.compact = false,
  });

  /// "Remove Shot", "Remove Primus 72 cl", "Remove open 1".
  final String semanticLabel;
  final VoidCallback? onTap;
  final IconData icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final side = compact ? 36.0 : 40.0;
    return HitSlop(
      slop: EdgeInsets.all((48 - side) / 2),
      child: Pressable(
        onTap: onTap,
        scale: 0.95,
        haptic: UmoHaptic.light,
        semanticLabel: semanticLabel,
        excludeSemantics: true,
        child: Container(
          width: side,
          height: side,
          decoration: BoxDecoration(
            color: UmoColors.dangerSubtle,
            borderRadius: BorderRadius.circular(
              compact ? UmoRadius.tile : UmoRadius.control,
            ),
            boxShadow: UmoShadow.removeButton,
          ),
          child: Icon(icon, size: 20, color: UmoColors.danger),
        ),
      ),
    );
  }
}

/// Takes touches up to [slop] outside its child, so a control drawn at 40 or
/// 44 pt keeps the board's layout and still gets a 48 pt target. A touch
/// out there lands on the child's nearest edge. It works only where the
/// ancestors are big enough to contain the touch (a row or card with room
/// around the control).
class HitSlop extends SingleChildRenderObjectWidget {
  const HitSlop({super.key, this.slop = const EdgeInsets.all(4), super.child});

  final EdgeInsets slop;

  @override
  RenderObject createRenderObject(BuildContext context) => RenderHitSlop(slop);

  @override
  void updateRenderObject(BuildContext context, RenderHitSlop renderObject) {
    renderObject.slop = slop;
  }
}

/// The render object of [HitSlop].
class RenderHitSlop extends RenderProxyBox {
  RenderHitSlop(this.slop);

  EdgeInsets slop;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!slop.inflateRect(Offset.zero & size).contains(position)) {
      return false;
    }
    const inset = 0.01;
    final inside = Offset(
      position.dx.clamp(0, math.max(0, size.width - inset)),
      position.dy.clamp(0, math.max(0, size.height - inset)),
    );
    if (hitTestChildren(result, position: inside) || hitTestSelf(inside)) {
      result.add(BoxHitTestEntry(this, inside));
      return true;
    }
    return false;
  }
}
