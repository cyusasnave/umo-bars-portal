import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/features/auth/presentation/splash/splash_mark.dart';
import 'package:umo_bars_portal/features/auth/presentation/splash/splash_status.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/brand_background.dart';

/// Plays the brand moment once, then calls `markSplashDone()`; the router
/// redirect picks the next screen. While the session check or a configuration
/// load keeps the router here, it shows quiet progress or the error card.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  /// Past this, the splash shows its own loading state (Storyboard "Timing").
  static const _cap = Duration(seconds: 3);
  static const _precacheLimit = Duration(milliseconds: 500);
  static const _layers = [
    AssetImage(BrandMark.sunAsset),
    AssetImage(BrandMark.horizonAsset),
    AssetImage(BrandMark.lettersAsset),
  ];

  // Preserve: this is the hand-off clock, so Reduce Motion must not shorten it.
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: SplashMark.handOff,
    animationBehavior: AnimationBehavior.preserve,
  );
  Timer? _capTimer;
  bool _capReached = false;
  bool _started = false;
  bool _holdsFirstFrame = false;

  @override
  void initState() {
    super.initState();
    if (ref.read(sessionControllerProvider).splashDone) {
      // Back here while the configuration loads: no second brand moment.
      _clock.value = 1;
      _capReached = true;
      _started = true;
    } else if (!WidgetsBinding.instance.firstFrameRasterized) {
      // Keep the native launch screen up until the layers are decoded, so the
      // hand-over never shows an empty blue frame.
      WidgetsBinding.instance.deferFirstFrame();
      _holdsFirstFrame = true;
    }
    _clock.addStatusListener(_onClock);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    Future.wait([for (final layer in _layers) precacheImage(layer, context)])
        .timeout(_precacheLimit, onTimeout: () => const [])
        .whenComplete(_start);
  }

  void _releaseFirstFrame() {
    if (!_holdsFirstFrame) return;
    _holdsFirstFrame = false;
    WidgetsBinding.instance.allowFirstFrame();
  }

  void _start() {
    _releaseFirstFrame();
    if (!mounted) return;
    _clock.forward();
    _capTimer = Timer(_cap, () {
      if (mounted) setState(() => _capReached = true);
    });
  }

  void _onClock(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    ref.read(sessionControllerProvider.notifier).markSplashDone();
    setState(() {});
  }

  @override
  void dispose() {
    _capTimer?.cancel();
    _releaseFirstFrame();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionControllerProvider);
    final controller = ref.read(sessionControllerProvider.notifier);
    final settled = _clock.isCompleted;
    final failure = session.stage == SessionStage.loadingConfig
        ? session.error
        : null;
    final waiting =
        failure == null &&
        (session.stage == SessionStage.booting ||
            session.stage == SessionStage.loadingConfig);
    final insets = MediaQuery.paddingOf(context);

    return Scaffold(
      backgroundColor: AuthColors.brandBlue,
      body: BrandBackground(
        tone: BrandTone.brand,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final belowMark = constraints.maxHeight / 2 + SplashMark.height / 2;
            return Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: SplashMark(
                    progress: _clock,
                    reduced: UmoMotion.reduced(context),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: belowMark + 40,
                  child: SplashProgress(
                    visible: settled && _capReached && waiting,
                    label: context.l10n.splashLoading,
                  ),
                ),
                if (settled && failure != null)
                  Positioned(
                    left: 16,
                    right: 16,
                    top: belowMark + 16,
                    bottom: math.max(insets.bottom, 16),
                    child: SplashErrorCard(
                      failure: failure,
                      onRetry: controller.loadConfigAndRoute,
                      onSignOut: controller.signOut,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
