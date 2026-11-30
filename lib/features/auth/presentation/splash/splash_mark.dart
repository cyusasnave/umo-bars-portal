import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/brand_background.dart';

/// The splash mark on one timeline (Canvas 1 Main, Canvas 9 "Launch and
/// splash"): the letters spring in from 94% (75% on Android), the horizon
/// draws out from the centre and the sun rises from behind it on the spring
/// curve. Under Reduce Motion the sun and horizon fade in over 200 ms; the
/// letters stay still (on Android they fade with them).
class SplashMark extends StatelessWidget {
  const SplashMark({
    super.key,
    required this.progress,
    required this.reduced,
    this.semanticLabel = 'Umo',
  });

  /// The whole splash, hand-off included; [progress] runs over it.
  static const handOff = Duration(milliseconds: 1100);

  /// The same box as the native launch image (800 × 605 px at 4x).
  static const width = 200.0;
  static const height = 151.0;

  /// Hides the sun below the horizon line.
  static const _sunClipHeight = 134.0;
  static const _sunDrop = height * 0.34;

  static const _sun = Image(
    image: AssetImage(BrandMark.sunAsset),
    width: width,
    height: height,
    fit: BoxFit.fill,
  );
  static const _horizon = Image(
    image: AssetImage(BrandMark.horizonAsset),
    width: width,
    height: height,
    fit: BoxFit.fill,
  );
  static const _letters = Image(
    image: AssetImage(BrandMark.lettersAsset),
    width: width,
    height: height,
    fit: BoxFit.fill,
  );

  final Animation<double> progress;
  final bool reduced;
  final String semanticLabel;

  static double _segment(double ms, int delay, int length) =>
      ((ms - delay) / length).clamp(0.0, 1.0);

  // Android's launch images hold the letters at 0.75 of the box (they must
  // fit the Android 12 icon circle), so the spring starts from there.
  static bool get _androidLaunch =>
      defaultTargetPlatform == TargetPlatform.android;
  static double get _lettersStart => _androidLaunch ? 0.75 : 0.94;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: semanticLabel,
      child: SizedBox(
        width: width,
        height: height,
        child: AnimatedBuilder(
          animation: progress,
          builder: (context, _) {
            final ms = progress.value * handOff.inMilliseconds;
            return reduced ? _still(ms) : _moving(ms);
          },
        ),
      ),
    );
  }

  Widget _moving(double ms) {
    final letters = UmoMotion.spring.transform(_segment(ms, 0, 900));
    final horizon = _segment(ms, 0, 450);
    final sun = UmoMotion.spring.transform(_segment(ms, 150, 900));
    // CSS keyframes: the horizon is fully opaque by 30% of its run.
    final horizonOpacity = UmoMotion.ease
        .transform((horizon / 0.3).clamp(0.0, 1.0))
        .clamp(0.0, 1.0);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        _sunLayer(_sunDrop * (1 - sun)),
        Opacity(
          opacity: horizonOpacity,
          child: Transform(
            alignment: const FractionalOffset(0.5, 0.9),
            transform: Matrix4.diagonal3Values(
              UmoMotion.ease.transform(horizon),
              1,
              1,
            ),
            child: _horizon,
          ),
        ),
        Transform.scale(
          scale: _lettersStart + (1 - _lettersStart) * letters,
          alignment: const FractionalOffset(0.5, 0.6),
          child: _letters,
        ),
      ],
    );
  }

  Widget _still(double ms) {
    final fade = Curves.ease.transform(_segment(ms, 0, 200));
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Opacity(opacity: fade, child: _sunLayer(0)),
        Opacity(opacity: fade, child: _horizon),
        // Android's native letters are smaller, so they fade in with the rest
        // rather than jump to full size.
        if (_androidLaunch)
          Opacity(opacity: fade, child: _letters)
        else
          _letters,
      ],
    );
  }

  Widget _sunLayer(double drop) => SizedBox(
    width: width,
    height: _sunClipHeight,
    child: Stack(
      children: [
        Positioned(
          left: 0,
          top: drop,
          width: width,
          height: height,
          child: _sun,
        ),
      ],
    ),
  );
}
