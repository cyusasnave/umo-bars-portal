import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/brand_background.dart';

/// Welcome's entrance timeline (Canvas 1 Main CSS). The tiles drop in on a
/// stagger; the text block rises after 250 ms. Under Reduce Motion both
/// become 200 ms fades (the tiles keep their stagger).
abstract final class WelcomeEntrance {
  static const length = Duration(milliseconds: 1180);
  static const reducedLength = Duration(milliseconds: 580);

  static const _drop = Cubic(0.2, 1.3, 0.4, 1);
  static const _rise = Cubic(0.2, 0.8, 0.2, 1);

  static double elapsed(AnimationController c) =>
      c.value * (c.duration?.inMilliseconds ?? 0);

  static double _segment(double ms, int delay, int length) =>
      ((ms - delay) / length).clamp(0.0, 1.0);

  /// (opacity, dy) for a tile; the opacity is full by 40% of the drop.
  static (double, double) tile(double ms, int delay, {required bool reduced}) {
    if (reduced) return (Curves.ease.transform(_segment(ms, delay, 200)), 0);
    final p = _segment(ms, delay, 800);
    final opacity = _drop.transform((p / 0.4).clamp(0.0, 1.0)).clamp(0.0, 1.0);
    return (opacity, -48 * (1 - _drop.transform(p)));
  }

  /// (opacity, dy) for the headline and subtitle.
  static (double, double) text(double ms, {required bool reduced}) {
    if (reduced) return (Curves.ease.transform(_segment(ms, 0, 200)), 0);
    final t = _rise.transform(_segment(ms, 250, 450));
    return (t, 12 * (1 - t));
  }
}

/// The floating tiles, decorative only. They are laid out on the canvas's
/// 393 × 460 area between the top bar and the headline, scaled to fit the
/// space this phone leaves (1:1 on a 393 × 852 screen).
class WelcomeTiles extends StatelessWidget {
  const WelcomeTiles({
    super.key,
    required this.entrance,
    required this.reduced,
  });

  static const designSize = Size(393, 460);
  static const _minScale = 0.35;

  final AnimationController entrance;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, space) {
                final scale = math.min(
                  space.maxWidth / designSize.width,
                  space.maxHeight / designSize.height,
                );
                // With large text or a short phone the space can shrink the
                // tiles to specks; below about a third of their size they
                // drop out instead.
                if (scale < _minScale) return const SizedBox.shrink();
                return FittedBox(
                  child: SizedBox.fromSize(
                    size: designSize,
                    child: AnimatedBuilder(
                      animation: entrance,
                      builder: (context, _) {
                        final ms = WelcomeEntrance.elapsed(entrance);
                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            for (final tile in _tiles) _placed(tile, ms),
                          ],
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _placed(_Tile tile, double ms) {
    final (opacity, dy) = WelcomeEntrance.tile(
      ms,
      tile.delay,
      reduced: reduced,
    );
    return Positioned(
      left: tile.left,
      top: tile.top + dy,
      child: Opacity(opacity: opacity, child: tile.child),
    );
  }

  // Canvas positions, measured from the top bar's bottom edge (y 102).
  static const _tiles = [
    _Tile(left: 190, top: 104, delay: 20, child: _LogoTile()),
    _Tile(
      left: 36,
      top: 122,
      delay: 120,
      child: _Circle(
        diameter: 84,
        degrees: 10,
        child: Icon(
          Symbols.sports_bar_rounded,
          size: 40,
          opticalSize: 24,
          color: AuthColors.brandGold,
        ),
      ),
    ),
    _Tile(
      left: 300,
      top: 76,
      delay: 220,
      child: _Circle(
        diameter: 70,
        degrees: 14,
        child: Text(
          'RWF',
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 18,
            height: 1,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.36,
            color: AuthColors.brandGold,
          ),
        ),
      ),
    ),
    _Tile(
      left: 60,
      top: 264,
      delay: 300,
      child: _Circle(
        diameter: 100,
        degrees: -12,
        child: Icon(
          Symbols.receipt_long_rounded,
          size: 46,
          opticalSize: 24,
          color: AuthColors.brandGold,
        ),
      ),
    ),
    _Tile(
      left: 248,
      top: 290,
      delay: 380,
      child: _Circle(
        diameter: 92,
        degrees: -6,
        child: Icon(
          Symbols.bar_chart_rounded,
          size: 42,
          opticalSize: 24,
          color: AuthColors.brandGold,
        ),
      ),
    ),
  ];
}

class _Tile {
  const _Tile({
    required this.left,
    required this.top,
    required this.delay,
    required this.child,
  });

  final double left;
  final double top;
  final int delay;
  final Widget child;
}

class _Circle extends StatelessWidget {
  const _Circle({
    required this.diameter,
    required this.degrees,
    required this.child,
  });

  final double diameter;
  final double degrees;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: degrees * math.pi / 180,
      child: Container(
        width: diameter,
        height: diameter,
        alignment: Alignment.center,
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
          color: AuthColors.welcomeTile,
          shape: BoxShape.circle,
        ),
        child: child,
      ),
    );
  }
}

/// The sun and horizon cropped into a 132 pt circle (no letters).
class _LogoTile extends StatelessWidget {
  const _LogoTile();

  static const _art = [BrandMark.sunAsset, BrandMark.horizonAsset];

  @override
  Widget build(BuildContext context) {
    return _Circle(
      diameter: 132,
      degrees: -8,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final asset in _art)
            Positioned(
              left: -28,
              top: -52,
              width: 188,
              height: 142,
              child: Image.asset(asset, fit: BoxFit.fill),
            ),
        ],
      ),
    );
  }
}
