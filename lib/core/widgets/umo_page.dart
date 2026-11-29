import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';

/// The direction-B page: #EEF1F9 with two soft rotated shapes behind content.
class UmoPage extends StatelessWidget {
  const UmoPage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: UmoColors.page,
      child: Stack(
        children: [
          _shape(left: -120, top: -60, size: 420, degrees: 32, color: UmoColors.pageShapeLight),
          _shape(right: -170, top: 220, size: 360, degrees: 28, color: UmoColors.pageShapeDark),
          Positioned.fill(child: child),
        ],
      ),
    );
  }

  Widget _shape({
    double? left,
    double? right,
    required double top,
    required double size,
    required double degrees,
    required Color color,
  }) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      width: size,
      height: size,
      child: IgnorePointer(
        child: Transform.rotate(
          angle: degrees * math.pi / 180,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(48),
            ),
          ),
        ),
      ),
    );
  }
}
