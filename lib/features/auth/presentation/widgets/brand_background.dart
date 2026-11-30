import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:umo_bars_portal/core/widgets/umo_page.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';

enum BrandTone {
  /// #F7F8FA with the soft auth photo, behind every form screen.
  light,

  /// Brand blue #3751B2: splash and Welcome.
  brand,

  /// The app's page (#EEF1F9 and its two shapes), no photo: in-app forms
  /// built from the onboarding widgets (Change password).
  app,
}

/// Full-bleed page behind an auth screen. Sets the status bar to match.
class BrandBackground extends StatelessWidget {
  const BrandBackground({
    super.key,
    required this.child,
    this.tone = BrandTone.light,
  });

  static const imageAsset = 'assets/brand/auth_background.png';

  final Widget child;
  final BrandTone tone;

  @override
  Widget build(BuildContext context) {
    if (tone == BrandTone.app) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: UmoPage(child: child),
      );
    }
    final light = tone == BrandTone.light;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: light ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: light ? AuthColors.page : AuthColors.brandBlue,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (light)
              const ExcludeSemantics(
                child: Image(
                  image: AssetImage(imageAsset),
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                ),
              ),
            child,
          ],
        ),
      ),
    );
  }
}

/// The Umo mark as its three layers (sun, horizon, letters), static. Splash
/// animates the same layers itself.
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.width = 200,
    this.showLetters = true,
    this.semanticLabel = 'Umo',
  });

  static const sunAsset = 'assets/brand/mark_sun.png';
  static const horizonAsset = 'assets/brand/mark_horizon.png';
  static const lettersAsset = 'assets/brand/mark_letters.png';

  /// The art is 960 × 726.
  static const aspectRatio = 960 / 726;

  final double width;
  final bool showLetters;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: semanticLabel,
      child: SizedBox(
        width: width,
        height: width / aspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(sunAsset),
            Image.asset(horizonAsset),
            if (showLetters) Image.asset(lettersAsset),
          ],
        ),
      ),
    );
  }
}
